extends CanvasLayer

signal continue_requested
@export_range(0.8, 3.0, 0.1) var announcement_duration: float = 1.8
var announcement_age := 0.0
var stage_number := 1
var wave_number := 1
var encounter := ""
var summary_shown := false
var total_gold := -1
var breakdown: Dictionary = {}
@onready var battle = get_parent()

func _ready():
	$Summary/Center/Panel/Body/Continue.pressed.connect(func(): $Summary.hide(); continue_requested.emit())
	LanguageSettings.language_changed.connect(refresh)
	$Announcement.hide()
	$Summary.hide()
	$Wallet.hide()

func update_wallet(value: int, rewards: Dictionary, key: String, enabled: bool):
	if key==encounter and total_gold==value and breakdown==rewards and $Wallet.visible==enabled: return
	if key!=encounter:
		encounter = key
		summary_shown = false
		$Summary.hide()
	$Wallet.visible = enabled
	total_gold = value
	breakdown = rewards.duplicate()
	refresh()

func announce(stage: int, wave: int, tutorial: bool):
	stage_number = stage
	wave_number = wave
	announcement_age = 0.0
	$Announcement.visible = not tutorial
	$Announcement.modulate.a = 0.0
	refresh()

func show_clear():
	if summary_shown: return
	summary_shown = true
	$Announcement.hide()
	$Summary.show()
	refresh()

func refresh():
	$Wallet/Gold.text = GameText.text("Gold : %d") % maxi(0,total_gold)
	$Announcement/Center/Panel/Text.text = GameText.text("Stage %d · Wave %d") % [stage_number,wave_number]
	var body = $Summary/Center/Panel/Body
	body.get_node("Title").text = GameText.text("Stage %d cleared!") % stage_number
	for entry in [["Kills","Enemy rewards: +%d G","kills"],["Waves","Wave rewards: +%d G","waves"],["Clear","Clear reward: +%d G","clear"],["First","First-clear bonus: +%d G","first_clear"]]:
		body.get_node(entry[0]).text = GameText.text(entry[1]) % int(breakdown.get(entry[2],0))
	var earned := 0
	for value in breakdown.values(): earned += int(value)
	body.get_node("Total").text = GameText.text("Gold earned this run: +%d G") % earned
	body.get_node("Wallet").text = GameText.text("Gold owned: %d G") % maxi(0,total_gold)
	body.get_node("Continue").text = GameText.text("Go to Camp") if battle.story_flow_enabled else GameText.text("Next Stage")

func _process(delta: float):
	if not $Announcement.visible: return
	# Readability uses real UI seconds, independent of battle speed; pause still freezes it.
	announcement_age += delta
	var fraction := announcement_age/announcement_duration
	$Announcement.modulate.a = smoothstep(0.0,0.15,fraction)*(1.0-smoothstep(0.68,1.0,fraction))
	if fraction>=1.0: $Announcement.hide()
