extends SceneTree
var failures := 0
func check(ok: bool, label: String):
	if not ok:
		failures += 1
		push_error(label)
func _initialize(): run.call_deferred()
func frames():
	for i in range(4): await process_frame
func run():
	var session = root.get_node("GameSession")
	CampaignEconomy.commit({"version":1,"economy_version":1,"gold":320,"unit_xp":{},"cleared":["stage_001"],"tutorial_completed":true,"skill_fragments":{}})
	session.open_hub()
	while session.loading: await process_frame
	var camp = current_scene
	for extent in [Vector2i(720,1280),Vector2i(720,1560),Vector2i(960,1280)]:
		root.size=extent
		for locale in ["en","ko","zh_TW","es","pt_BR"]:
			root.get_node("LanguageSettings").set_language(locale,false)
			check(TranslationServer.translate("Shop")=={"en":"Shop","ko":"상점","zh_TW":"商店","es":"Tienda","pt_BR":"Loja"}[locale],"Camp translations are registered for "+locale)
			await frames()
			for shop_name in ["Training","Fragments"]:
				check(camp.body.get_node("Shop/"+shop_name+"/Content/Text/Price").text==TranslationServer.translate("Buy with Gold"),"Shop card replaces fixed gold amounts with a purchase label")
			var screen = Rect2(Vector2.ZERO,root.get_visible_rect().size)
			for name in ["Depart","TitleScreen"]:
				var button = camp.get_node("Margin/Layout/"+name)
				check(screen.encloses(button.get_global_rect()),"Camp footer fits "+locale)
				check(button.size.y>=64,"Camp footer has large touch targets")
			for name in ["Training","Fragments"]:
				var button = camp.body.get_node("Shop/"+name)
				for child in button.get_node("Content/Text").get_children():
					check(button.get_global_rect().encloses(child.get_global_rect()),"Shop content fits card: "+locale+" "+name+" "+child.name)
			for card in camp.cards:
				check(card.size.x>=80 and card.size.y>=140,"Portraits remain usable touch targets")
			camp._training()
			await frames()
			check(screen.encloses(camp.get_node("Dialog/Center/Panel").get_global_rect()),"Training modal fits "+locale)
			camp._cancel()
			camp._fragments()
			camp._choose_fragment(1)
			await frames()
			check(screen.encloses(camp.get_node("Dialog/Center/Panel").get_global_rect()),"Fragment confirmation fits "+locale)
			camp._cancel()
	print("CAMP / FIVE LOCALES / THREE PORTRAIT EXTENTS: %d failures" % failures)
	quit(1 if failures else 0)
