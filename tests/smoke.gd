extends SceneTree
# Executar somente com dados de usuario isolados (CI usa XDG_DATA_HOME).
var failures: int = 0
var checks: int = 0
var game
const TEST_PATHS = ["user://expedition.save","user://expedition.tmp","user://profile.save","user://profile.tmp","user://settings.cfg"]

func _initialize() -> void:
 call_deferred("run")

func check(condition: bool, message: String) -> void:
 checks += 1
 if not condition:
  failures += 1
  push_error("SMOKE: "+message)
 else:
  print("OK: "+message)

func run() -> void:
 for path in TEST_PATHS:
  if FileAccess.file_exists(path):
   push_error("SMOKE: dados existentes; use um diretorio isolado. Nenhum arquivo alterado.")
   quit(2)
   return
 var scene = load("res://main.tscn") as PackedScene
 if scene == null:
  quit(2)
  return
 game = scene.instantiate()
 root.add_child(game)
 await process_frame
 check(game.phase=="menu","menu inicial")
 game.open_settings("menu")
 game.set_economy_mode()
 check(game.fps_limit==30 and not game.ambient_particles and not game.card_motion,"modo economico")
 game.load_settings()
 check(Engine.max_fps==30 and FileAccess.file_exists("user://settings.cfg"),"configuracao persistida")
 game.adjust_volume("music",-100)
 game.adjust_volume("effects",-100)
 game.load_settings()
 check(game.music_volume==0 and game.effects_volume==0,"volumes independentes persistidos")
 game.adjust_volume("music",50)
 check(game.music_volume==50 and game.effects_volume==0,"volume de musica independente")
 game.handle_back()
 check(game.phase=="menu","voltar das configuracoes")
 for theme_id in ["explore","battle","boss"]:
  var stream: AudioStreamWAV = game.game_audio.build_theme(theme_id)
  var score: Dictionary = game.game_audio.THEMES[theme_id]
  var expected_frames: int = roundi(32.0*30.0/float(score.bpm)*stream.mix_rate)
  check(stream.data.size()==expected_frames*2 and stream.loop_end==expected_frames and stream.loop_mode==AudioStreamWAV.LOOP_FORWARD,"loop de audio "+theme_id)
  var peak: int = 0
  var pcm: PackedByteArray = stream.data
  for offset in range(0,pcm.size(),2):
   peak = maxi(peak,absi(pcm.decode_s16(offset)))
  check(peak>0 and peak<32767,"audio sem silencio total ou clipping "+theme_id)
 for cue_id in ["card","hit","guard","potion","victory","defeat"]:
  var cue: AudioStreamWAV = game.game_audio.build_effect(cue_id)
  check(cue.data.size()==cue.mix_rate*2 and cue.loop_mode==AudioStreamWAV.LOOP_DISABLED,"efeito "+cue_id)
 for hero in ["warrior","mage","renegade"]:
  game.show_hero_selection()
  game.choose_hero(hero)
  check(game.phase=="route" and game.deck.size()==10 and game.route_rows.size()==7,"nova expedicao "+hero)
  var lane: int = game.route_rows[0].find("blood")
  game.select_room(lane)
  await process_frame
  check(game.phase=="combat" and game.hand.size()==5 and game.hp==game.max_hp,"combate inicial "+hero)
  check(game.valid_checkpoint(game.read_checkpoint()),"checkpoint de combate "+hero)
  var stable: Dictionary = game.read_checkpoint()
  if stable.is_empty():
   quit(1)
   return
  var invalid: Dictionary = stable.duplicate(true)
  invalid["hand"].append("card_inexistente")
  check(not game.valid_checkpoint(invalid),"rejeitar carta invalida "+hero)
  invalid = stable.duplicate(true)
  invalid["phase"] = "event_result"
  invalid["stage"] = 1
  invalid["event_outcome"] = "Resultado invalido"
  check(not game.valid_checkpoint(invalid),"rejeitar resultado fora de evento "+hero)
  invalid = stable.duplicate(true)
  invalid["phase"] = "reward"
  invalid["stage"] = 1
  invalid["reward_options"] = ["heavy","heavy","heavy"]
  check(not game.valid_checkpoint(invalid),"rejeitar recompensas duplicadas "+hero)
  game.gold = -1
  check(not game.save_checkpoint(),"impedir gravacao de estado invalido "+hero)
  game.gold = stable.gold
  check(game.read_checkpoint()==stable,"checkpoint anterior preservado "+hero)

  game.open_inspection("draw")
  check(not game.hud.visible and game.inspector.get_child_count()>0,"consulta bloqueia controles "+hero)
  game.handle_back()
  check(game.hud.visible and game.inspector.get_child_count()==0,"voltar da consulta "+hero)
  var original_hp: int = game.hp
  game.hp -= 5
  game.open_potion_inventory()
  game.use_potion(0)
  check(game.hp==original_hp and game.potions.is_empty(),"pocao de cura "+hero)
  var played: bool = false
  for i in range(game.hand.size()):
   if game.card_data(game.hand[i]).cost<=game.energy:
    await game.play_card(i)
    played = true
    break
  check(played and game.phase=="combat" and not game.busy,"jogar carta "+hero)
  var saved: Dictionary = game.read_checkpoint()
  check(not saved.is_empty(),"salvamento apos carta "+hero)
  if saved.is_empty():
   break
  game.save_and_menu()
  game.resume_run()
  check(game.phase=="combat" and game.hp==saved.hp and game.hand==saved.hand and game.rng.state==saved.rng_state,"retomar combate "+hero)
  await game.end_turn()
  check(game.phase=="combat" and game.turn==2 and not game.busy,"avancar turno "+hero)
  game.save_and_menu()
  await process_frame
 # Cada chefe usa a sala final e mantem a fase ao carregar.
 for boss in ["wizard","warden","bloodlord"]:
  game.show_hero_selection()
  game.choose_hero("warrior")
  game.stage = 6
  game.route_history.assign([1,1,1,1,1,1,0])
  game.start_battle(boss)
  game.enemy_hp = int(game.enemy_max/2)
  game.turn = 2
  game.intent = game.next_intent()
  check(game.boss_phase==2,"segunda fase "+boss)
  check(game.save_checkpoint(),"gravar chefe "+boss)
  game.save_and_menu()
  game.resume_run()
  check(game.enemy_id==boss and game.boss_phase==2,"retomar chefe "+boss)
  game.save_and_menu()
  await process_frame
 # Perfil deve premiar exatamente uma vez um resultado.
 var result: Dictionary = game.progress.record_result("smoke-test-id","warrior",7,7,true,0,0)
 var xp: int = game.progress.data.xp
 game.progress.record_result("smoke-test-id","warrior",7,7,true,0,0)
 check(not result.is_empty() and xp==130 and game.progress.data.xp==xp,"perfil sem XP duplicado")
 game.progress.load_profile()
 check(game.progress.data.wins==1 and game.progress.data.xp==130,"perfil recuperado")
 game.queue_free()
 await process_frame
 for path in TEST_PATHS:
  if FileAccess.file_exists(path):
   DirAccess.remove_absolute(path)
 print("CARD_ROGUE_SMOKE: %d checks, %d failures" % [checks,failures])
 quit(1 if failures>0 else 0)
