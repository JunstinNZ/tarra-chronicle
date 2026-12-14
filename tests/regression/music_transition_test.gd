extends SceneTree
var failures := 0
func check(ok: bool, label: String):
 if not ok:
  failures += 1
  push_error(label)
func _initialize(): run.call_deferred()
func run():
 var music=root.get_node("MusicDirector")
 music.fade_out_seconds=0.2
 music.fade_in_seconds=0.2
 var normal: AudioStream=load("res://assets/audio/tactical/chasing_daylight.ogg")
 var boss: AudioStream=load("res://assets/audio/tactical/signal_to_noise.ogg")
 var title: AudioStream=load("res://assets/audio/piano/forget_me_not.ogg")
 check(normal.loop and boss.loop,"Both replacement tracks loop")
 check(normal.get_length()>180.0 and boss.get_length()>180.0,"Long-form arrangements retained")
 music.play_track(normal)
 await create_timer(0.3).timeout
 check(music.gain>0.99,"Initial track fades in")
 var tween=music.transition
 music.play_track(normal)
 check(music.transition==tween and music.phase==&"idle","Same wave music never restarts or creates a fade")
 music.play_track(boss)
 check(music.get_node("Player").stream==normal and music.phase==&"out","Old track remains while fading out")
 await create_timer(0.08).timeout
 check(music.gain>0 and music.gain<1,"Intermediate fade gain is gradual")
 paused=true
 await create_timer(0.5).timeout
 paused=false
 check(music.get_node("Player").stream==boss and music.gain>0.99,"Fade completes through pause independently of battle speed")
 music.play_track(normal)
 music.play_track(title)
 await create_timer(0.5).timeout
 check(music.get_node("Player").stream==title,"Latest request wins during an in-flight fade")
 var battle=load("res://scenes/battle/battle.tscn").instantiate()
 battle.progression_enabled=false
 battle.resume_campaign=false
 root.add_child(battle)
 await process_frame
 await create_timer(0.5).timeout
 check(music.get_node("Player").stream==normal,"Ordinary encounter selects the tactical theme")
 check(not battle.get_node("Audio/Music").playing,"Local scene player never doubles global music")
 var normal_units: Array=battle.units.duplicate(true)
 var normal_wave: int=battle.wave
 battle._restart(true)
 await create_timer(0.5).timeout
 check(music.get_node("Player").stream==boss,"Boss encounter fades into the darker theme")
 battle.snapshot = {"units":normal_units,"wave":normal_wave,"turn":1}
 battle._undo()
 await create_timer(0.5).timeout
 check(music.get_node("Player").stream==normal,"Undo restores ordinary wave music")
 battle.set_battle_speed(3.0)
 check(music.get_node("Player").pitch_scale==1.0,"3x combat does not accelerate or pitch-shift music")
 battle.get_node("Audio").battle_music_enabled=false
 battle.get_node("Audio").select_wave_music()
 await create_timer(0.5).timeout
 check(music.get_node("Player").stream==null,"Inspector disable still fades battle music out")
 battle.queue_free()
 await process_frame
 check(is_instance_valid(music.get_node("Player")),"Scene destruction preserves the music player for smooth transitions")
 music.play_track(null)
 await create_timer(0.3).timeout
 check(music.get_node("Player").stream==null and music.gain==0,"Explicit stop fades to silence")
 print("MUSIC FADES / BOSS SELECTION / CONTINUITY: %d failures" % failures)
 quit(1 if failures else 0)
