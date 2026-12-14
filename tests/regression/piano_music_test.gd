extends SceneTree
var failures := 0
func check(ok: bool, label: String):
 if not ok:
  failures += 1
  push_error(label)
func _initialize(): run.call_deferred()
func run():
 var path := "user://audio_settings.cfg"
 var existed := FileAccess.file_exists(path)
 var original := FileAccess.get_file_as_bytes(path) if existed else PackedByteArray()
 for volume in [0.0,0.4]:
  var config := ConfigFile.new()
  config.set_value("audio","music",volume)
  config.save(path)
  var title=load("res://scenes/flow/title_screen.tscn").instantiate()
  root.add_child(title)
  await process_frame
  var music: AudioStreamPlayer=title.get_node("Music")
  check(music.stream is AudioStreamOggVorbis and music.stream.loop,"Title uses looping piano Ogg")
  check(music.stream.get_length()>60,"Complete calm recording retained")
  check(music.bus==&"Music","Title routes through adjustable Music bus")
  check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music"))==(volume==0.0),"Title respects saved mute")
  if DisplayServer.get_name()!="headless":
   var capture:=AudioEffectCapture.new()
   var index:=AudioServer.get_bus_effect_count(0)
   AudioServer.add_bus_effect(0,capture)
   await create_timer(0.8).timeout
   capture.clear_buffer()
   await create_timer(0.25).timeout
   var peak:=0.0
   for sample in capture.get_buffer(capture.get_frames_available()): peak=maxf(peak,maxf(absf(sample.x),absf(sample.y)))
   check(peak<0.00001 if volume==0.0 else peak>0.00001,"Actual title piano output follows saved volume/mute")
   AudioServer.remove_bus_effect(0,index)
  title.queue_free()
  await process_frame
 if existed:
  var file:=FileAccess.open(path,FileAccess.WRITE)
  file.store_buffer(original)
  file.close()
 else: DirAccess.remove_absolute(path)
 print("PIANO TITLE / SAVED VOLUME / OUTPUT: %d failures" % failures)
 quit(1 if failures else 0)
