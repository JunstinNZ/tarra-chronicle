extends SceneTree
var failures := 0
var report: Array = []
func check(ok: bool,label: String):
 if not ok:
  failures+=1
  push_error(label)
func _initialize(): run.call_deferred()
func run():
 for key in ["kain","lena","erin","guard","lucian","sera"]:
  var definition: UnitDefinition=load("res://data/units/allies/"+key+".tres")
  var physical: bool=definition.role in [UnitDefinition.Role.SWORD,UnitDefinition.Role.AXE,UnitDefinition.Role.BOW]
  check(definition.individual_stat_growth,"All active allies author independent growth")
  var rows: Array=[]
  var previous: Dictionary={}
  for level in [1,2,5,10,20,30]:
   var model: Dictionary={"definition":definition}
   ProgressionRules.apply(model,level)
   check((model.atk>model.matk*2) if physical else (model.matk>model.atk*2),"Primary attack stays clearly role-aligned through level thirty")
   if definition.role in [UnitDefinition.Role.SWORD,UnitDefinition.Role.AXE]: check(model.def>model.mdef,"Melee defense profile survives growth")
   if not physical: check(model.mdef>model.def,"Caster magical defense profile survives growth")
   if not previous.is_empty():
    for stat in ["max_hp","atk","matk","def","mdef"]: check(model[stat]>=previous[stat],"Leveling never reduces a stat")
   var snapshot=model.duplicate(true)
   ProgressionRules.apply(model,level)
   check(model==snapshot,"Growth recomputes from definition instead of compounding")
   rows.append({"level":level,"hp":model.max_hp,"atk":model.atk,"def":model.def,"matk":model.matk,"mdef":model.mdef})
   previous=model
  check(definition.physical_attack_growth>definition.magical_attack_growth if physical else definition.magical_attack_growth>definition.physical_attack_growth,"Primary and secondary attacks have distinct role growth")
  report.append({"key":key,"name":definition.display_name,"growth":{"hp":definition.hp_growth,"atk":definition.physical_attack_growth,"matk":definition.magical_attack_growth,"def":definition.physical_defense_growth,"mdef":definition.magical_defense_growth},"levels":rows})
 var blue: UnitDefinition=load("res://data/units/enemies/new_roster/slime_blue.tres")
 var green: UnitDefinition=load("res://data/units/enemies/new_roster/slime_green.tres")
 var red: UnitDefinition=load("res://data/units/enemies/new_roster/slime_red.tres")
 for level in [1,10,30]:
  var models: Array=[]
  for definition in [blue,green,red]:
   var model: Dictionary={"definition":definition}
   ProgressionRules.apply(model,level)
   check(not definition.individual_stat_growth,"Existing enemies keep legacy shared growth")
   check(model.atk==roundi(definition.attack*(1.0+definition.offense_growth*(level-1))) and model.mdef==roundi(definition.magic_defense*(1.0+definition.defense_growth*(level-1))),"Enemy values are backward compatible")
   models.append(model)
  check(models[0].max_hp<models[1].max_hp and models[1].max_hp<models[2].max_hp and models[0].atk<models[1].atk and models[1].atk<models[2].atk,"Blue < Green < Red remains true")
 var file=FileAccess.open("res://docs/simulation/role_growth_20261021.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(report,"  "))
 file.close()
 print("ROLE STATS / GROWTH / ENEMY COMPATIBILITY: %d failures" % failures)
 quit(1 if failures else 0)
