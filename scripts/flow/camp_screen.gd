extends Control

const CARD = preload("res://scenes/ui/camp_card.tscn")
const SafeArea = preload("res://scripts/ui/safe_area.gd")
@export var catalog: GameContentCatalog
@onready var body = $Margin/Layout/Scroll/Body
@onready var dialog = $Dialog/Center/Panel/Body
@onready var unit_details = $UnitDetails
var party: Array = []
var data: Dictionary = {}
var selected: int = 0
var pending_slot: int = -1
var pending_cost: int = -1
var cards: Array = []
var purchasing: bool = false
var departure_stage: int = 0

func _ready():
	if GameSession._campaign==null:
		GameSession.to_title()
		return
	departure_stage = GameSession.hub_stage
	party = catalog.units.filter(func(unit): return unit.allegiance==UnitDefinition.Allegiance.ALLY).slice(0,6)
	var order = ["kain","lena","erin","guard","sera","lucian"]
	party.sort_custom(func(a,b): return order.find(str(a.unit_key))<order.find(str(b.unit_key)))
	var previous = CampaignEconomy.read()
	data = CampaignEconomy.migrate(previous,party)
	if data!=previous and not CampaignEconomy.commit(data):
		body.get_node("Notice").text = tr("Could not save. Please try again.")
		body.get_node("Notice").show()
	for i in range(party.size()):
		var card = CARD.instantiate()
		body.get_node("Party").add_child(card)
		card.get_node("Portrait").texture = party[i].portrait
		card.get_node("Footer/Role").texture = load("res://assets/ui/icons/roles/%s.svg" % UnitDefinition.role_label(party[i].role).to_lower())
		card.get_node("Footer/RoleShadow").texture = card.get_node("Footer/Role").texture
		card.pressed.connect(_select.bind(i))
		cards.append(card)
	body.get_node("Summary/Row/Info/Details").pressed.connect(func(): $UnitDetails.show_unit(_details_model(selected)))
	body.get_node("Shop/Training").pressed.connect(_training)
	body.get_node("Shop/Fragments").pressed.connect(_fragments)
	body.get_node("Top/Settings").pressed.connect(_options)
	body.get_node("Journey/Row/Text/Stage").item_selected.connect(_stage_selected)
	$Margin/Layout/Depart.pressed.connect(_depart)
	$Margin/Layout/TitleScreen.pressed.connect(GameSession.to_title)
	dialog.get_node("Cancel").pressed.connect(_cancel)
	dialog.get_node("Buy").pressed.connect(_purchase)
	dialog.get_node("Slot2").pressed.connect(_choose_fragment.bind(1))
	dialog.get_node("Slot3").pressed.connect(_choose_fragment.bind(2))
	# Camp options share working audio/language controls, without battle actions.
	$Options.body.get_node("Restart").hide()
	$Options.body.get_node("Resume").text = tr("Return to Camp")
	LanguageSettings.language_changed.connect(_refresh)
	get_viewport().size_changed.connect(_layout)
	MusicDirector.play_track(preload("res://assets/audio/piano/forget_me_not.ogg"))
	_layout()
	_refresh()

func _layout():
	SafeArea.apply_to_margin($Margin)
	var width = get_viewport_rect().size.x
	$Dialog/Center/Panel.custom_minimum_size.x = minf(640,width-40)
	body.get_node("Summary/Row/Portrait").custom_minimum_size.x = minf(235,width*0.32)

func _select(index: int):
	selected = index
	body.get_node("Notice").text = ""
	body.get_node("Notice").hide()
	_refresh()

func _details_model(index: int) -> Dictionary:
	var unit: UnitDefinition = party[index]
	var xp = int(data.get("unit_xp",{}).get(str(unit.unit_key),0))
	var model = {"id":index,"definition":unit,"name":unit.display_name,"enemy":false,"size":1,"xp":xp,"weapon":unit.weapon,"element":unit.element,"skills":unit.skills.duplicate(),"camp_preview":true,"locked_slots":[]}
	ProgressionRules.apply(model,maxi(unit.base_level,ProgressionRules.level_for_xp(xp)))
	for slot in range(unit.skills.size()):
		if not CampaignEconomy.unlocked(data,unit,slot): model.locked_slots.append(slot)
	model["special_actions"] = [{"name":"Basic Action (No Slot)","description":BasicAttackRules.description(model)}]
	return model

func _refresh():
	data = CampaignEconomy.read()
	body.get_node("Top/Gold").text = "%d G" % maxi(0,int(data.get("gold",0)))
	for i in range(cards.size()):
		cards[i].get_node("Footer/Name").text = tr(party[i].display_name)
		cards[i].get_node("Footer/Level").text = "Lv. %d" % _details_model(i).level
		cards[i].add_theme_stylebox_override("normal",get_theme_stylebox("Selected" if i==selected else "Card","CampStyles"))
	var model = _details_model(selected)
	var portrait: AtlasTexture = party[selected].portrait as AtlasTexture
	if portrait!=null:
		var crop = AtlasTexture.new()
		crop.atlas = portrait.atlas
		var side = minf(portrait.region.size.x*1.45,portrait.atlas.get_width())
		var left = clampf(portrait.region.get_center().x-side*0.5,0,portrait.atlas.get_width()-side)
		crop.region = Rect2(left,maxf(0,portrait.region.position.y-25),side,side)
		crop.filter_clip = true
		body.get_node("Summary/Row/Portrait").texture = crop
	else: body.get_node("Summary/Row/Portrait").texture = party[selected].portrait
	body.get_node("Summary/Row/Info/Identity").text = "%s · %s" % [tr(party[selected].display_name),tr(UnitDefinition.role_display_label(party[selected].role))]
	var needed = ProgressionRules.total_for_level(mini(30,model.level+1))-ProgressionRules.total_for_level(model.level)
	var earned = model.xp-ProgressionRules.total_for_level(model.level)
	body.get_node("Summary/Row/Info/Level").text = tr("Level %d") % model.level+" · EXP %d/%d" % [earned,needed] if model.level<30 else tr("Maximum level")
	body.get_node("Summary/Row/Info/Stats").text = "%s  %d\n%s  %d   %s  %d\n%s  %d   %s  %d" % [tr("HP"),model.max_hp,tr("ATK"),model.atk,tr("DEF"),model.def,tr("MATK"),model.matk,tr("MDEF"),model.mdef]
	body.get_node("Shop/Training/Content/Text/Subtitle").text = tr("Train the selected ally")
	body.get_node("Shop/Training/Content/Text/Title").text = tr("Experience Training")
	body.get_node("Shop/Fragments/Content/Text/Title").text = tr("Skill Fragments")
	body.get_node("Shop/Training/Content/Text/Price").text = tr("Buy with Gold")
	body.get_node("Shop/Fragments/Content/Text/Subtitle").text = tr("Learn Link Skills 2 and 3")
	body.get_node("Shop/Fragments/Content/Text/Price").text = tr("Buy with Gold")
	var options = body.get_node("Journey/Row/Text/Stage")
	options.clear()
	var campaign: CampaignDefinition = GameSession._campaign
	if GameSession.hub_stage==0:
		options.add_item(tr("Prologue"),0)
	else:
		for stage in campaign.stages:
			if stage.stage_number<=GameSession.hub_stage:
				options.add_item("%d · %s" % [stage.stage_number,tr(stage.display_name)],stage.stage_number)
		options.select(options.get_item_index(departure_stage))
	$Margin/Layout/Depart.text = tr("Begin Prologue") if GameSession.hub_stage==0 else (tr("Replay Stage %d") % departure_stage if "stage_%03d" % departure_stage in data.get("cleared",[]) else tr("Depart for Next Stage"))
	$Options.body.get_node("Resume").text = tr("Return to Camp")
	if $Dialog.visible:
		if pending_slot==-1: _training()
		else: _fragments()

func _stage_selected(index: int):
	departure_stage = body.get_node("Journey/Row/Text/Stage").get_item_id(index)
	_refresh()

func _depart():
	if $Dialog.visible or $UnitDetails.is_open(): return
	GameSession.launch(departure_stage)

func _options():
	$Options.open()
	$Options.body.get_node("Restart").hide()
	$Options.body.get_node("Resume").text = tr("Return to Camp")

func _training():
	data = CampaignEconomy.read()
	pending_cost = CampaignEconomy.training_cost(data,party[selected])
	pending_slot = -1
	$Dialog.show()
	dialog.get_node("Title").text = tr("Experience Training")+" · "+tr(party[selected].display_name)
	var before = _details_model(selected)
	var after = before.duplicate(true)
	var xp = mini(ProgressionRules.total_for_level(30),before.xp+CampaignEconomy.RULES.training_xp)
	ProgressionRules.apply(after,ProgressionRules.level_for_xp(xp))
	dialog.get_node("Description").text = tr("Gain %d EXP for %d G.") % [CampaignEconomy.RULES.training_xp,pending_cost]+"\n\n"+tr("Level %d") % before.level+" → %d\nEXP %d → %d\n" % [after.level,before.xp,xp]+"%s %d → %d\n%s %d → %d\n%s %d → %d" % [tr("HP"),before.max_hp,after.max_hp,tr("ATK"),before.atk,after.atk,tr("MATK"),before.matk,after.matk]
	dialog.get_node("Slot2").hide()
	dialog.get_node("Slot3").hide()
	dialog.get_node("Buy").show()
	dialog.get_node("Buy").text = tr("Buy for %d G") % pending_cost
	dialog.get_node("Buy").disabled = int(data.get("gold",0))<pending_cost or before.level>=30
	dialog.get_node("Cancel").grab_focus()

func _fragments():
	data = CampaignEconomy.read()
	pending_slot = -2
	$Dialog.show()
	dialog.get_node("Title").text = tr("Skill Fragments")+" · "+tr(party[selected].display_name)
	dialog.get_node("Description").text = tr("Collect %d fragments to learn a link skill. Link 1 is available from the start.") % CampaignEconomy.RULES.fragments_required
	for slot in [1,2]:
		var button = dialog.get_node("Slot%d" % (slot+1))
		var skill: SkillDefinition = party[selected].skills[slot]
		button.visible = skill.effect!=SkillDefinition.Effect.NONE
		button.text = "%s\n%d / %d · %d G" % [tr(skill.display_name),CampaignEconomy.fragments(data,party[selected],slot),CampaignEconomy.RULES.fragments_required,CampaignEconomy.fragment_cost(data,party[selected],slot)]
		button.disabled = CampaignEconomy.unlocked(data,party[selected],slot)
		if button.disabled: button.text = tr(skill.display_name)+" · "+tr("Learned")
	dialog.get_node("Buy").hide()
	dialog.get_node("Cancel").grab_focus()

func _choose_fragment(slot: int):
	data = CampaignEconomy.read()
	pending_cost = CampaignEconomy.fragment_cost(data,party[selected],slot)
	pending_slot = slot
	var skill: SkillDefinition = party[selected].skills[slot]
	dialog.get_node("Description").text = tr(skill.display_name)+"\n"+unit_details.describe_skill(skill)+"\n\n"+tr("Collect %d fragments to learn a link skill. Link 1 is available from the start.") % CampaignEconomy.RULES.fragments_required
	dialog.get_node("Buy").show()
	dialog.get_node("Buy").text = tr("Buy for %d G") % pending_cost
	dialog.get_node("Buy").disabled = int(data.get("gold",0))<pending_cost

func _purchase():
	if purchasing or pending_slot==-2 or not $Dialog.visible: return
	purchasing = true
	dialog.get_node("Buy").disabled = true
	var ok = CampaignEconomy.purchase(party[selected],pending_slot,pending_cost)
	pending_slot = -2
	$Dialog.hide()
	_refresh()
	body.get_node("Notice").text = tr("Purchase complete.") if ok else tr("Purchase failed. Check your gold and try again.")
	body.get_node("Notice").show()
	purchasing = false

func _cancel():
	$Dialog.hide()
	body.get_node("Shop/Training").grab_focus()

func _unhandled_key_input(event: InputEvent):
	if event.is_action_pressed("ui_cancel") and $Dialog.visible:
		_cancel()
		get_viewport().set_input_as_handled()
