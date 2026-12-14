extends SceneTree
var failures := 0
func _initialize(): run.call_deferred()
func capture(name: String):
 for frame in range(3): await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://docs/previews/locale-"+name+".png")
func run():
 var settings=root.get_node("LanguageSettings")
 var session=root.get_node("GameSession")
 var b=load("res://scenes/battle/battle.tscn").instantiate()
 b.progression_enabled=false
 b.resume_campaign=false
 root.add_child(b)
 await process_frame
 for locale in ["zh_TW","es","pt_BR"]:
  settings.set_language(locale,false)
  b.get_node("PauseMenu").open()
  await capture(locale+"-options")
  b.get_node("PauseMenu").close()
  b._show_unit_details(0)
  b.unit_details.select_skill(b.unit_catalog[0].link_skill_2)
  await capture(locale+"-details")
  b.unit_details.close()
 b.queue_free()
 await process_frame
 var title=load("res://scenes/flow/title_screen.tscn").instantiate()
 root.add_child(title)
 for locale in ["zh_TW","es","pt_BR"]:
  settings.set_language(locale,false)
  await capture(locale+"-title")
 title.queue_free()
 await process_frame
 var campaign: CampaignDefinition=load("res://data/campaigns/main_campaign.tres")
 var stages: Array=campaign.stages.duplicate()
 stages.push_front(campaign.tutorial_stage)
 for locale in ["zh_TW","es","pt_BR"]:
  settings.set_language(locale,false)
  for stage in stages:
   session.story_stage=stage
   var story=load("res://scenes/flow/story_screen.tscn").instantiate()
   root.add_child(story)
   for page in range(stage.story_pages.size()):
    story.page=page
    story._refresh()
    for frame in range(3): await process_frame
    var bottom: float=story.get_node("Margin/Body/Next").get_global_rect().end.y
    if bottom>root.get_visible_rect().size.y-8:
     failures+=1
     push_error("Story overflow: %s stage%d page%d bottom%.1f" % [locale,stage.stage_number,page,bottom])
    if stage.stage_number==3 and page==0: await capture(locale+"-story")
   story.queue_free()
   await process_frame
 print("EXTRA LOCALE RENDER / ALL STORY PAGES: %d failures" % failures)
 await create_timer(0.2).timeout
 quit(1 if failures else 0)
