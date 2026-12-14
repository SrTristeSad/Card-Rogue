extends SceneTree
# Executar somente com dados de usuario isolados (CI usa XDG_DATA_HOME).
var failures: int = 0
var checks: int = 0
var game
const TEST_PATHS = ["user://expedition.save","user://expedition.tmp","user://expedition.bak","user://expedition.bak.tmp","user://profile.save","user://profile.tmp","user://settings.cfg"]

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
 check(game.encounter_pool("blood",0,7).size()==3 and game.encounter_pool("blood",2,7).size()==5,"variedade comum por etapa")
 check(game.encounter_pool("demon",1,7).size()==3 and game.encounter_pool("demon",2,7).size()==4,"variedade elite por etapa")
 check(game.encounter_pool("wizard",6,7).size()==3,"tres chefes preservados")
 check(game.encounter_pool("blood",2,4)==["blood"] and game.encounter_pool("demon",2,4)==["demon"] and game.encounter_pool("wizard",3,4)==["wizard"],"rotas antigas preservadas")
 check(game.encounter_health("demon",0,7)==44 and game.encounter_health("demon",1,7)==49 and game.encounter_health("demon",2,7)==54,"curva de HP das elites")
 check(game.encounter_health("demon",0,4)==48 and game.encounter_health("warden",6,7)==106,"HP legado e chefes")

 check(game.potion_status("heal")=="Uso apenas em combate","pocao fora de combate")
 var old_hp: int = game.hp
 var old_max: int = game.max_hp
 var old_gold: int = game.gold
 game.hp = 8
 game.max_hp = 72
 game.gold = 5
 check(game.event_hint("chest").contains("Risco fatal"),"risco fatal do bau")
 check(game.event_hint("gamble").contains("Risco fatal"),"risco fatal da aposta")
 check(game.event_hint("fountain").contains("18 HP"),"cura efetiva da fonte")
 check(game.shop_upgrade_hint("strike").contains("15 ouro"),"custo faltante de melhoria")
 game.gold = 20
 check(game.shop_upgrade_hint("strike").contains("10 de dano"),"previsao de melhoria real")
 check(game.shop_upgrade_hint("strike+").contains("nao pode"),"carta melhorada bloqueada")
 game.hp = old_hp
 game.max_hp = old_max
 game.gold = old_gold

 check(game.hero_accent("warrior")!=game.hero_accent("mage") and game.hero_accent("mage")!=game.hero_accent("renegade"),"paletas dos herois")
 check(game.room_accent("rest")!=game.room_accent("demon") and game.room_accent("event")!=game.room_accent("wizard"),"paletas das salas")

 check(game.card_type_name("rupture")=="Ataque" and game.card_type_name("blood_guard")=="Defesa","categorias visuais")
 check(game.card_type_name("combo")=="Ataque e defesa" and game.card_type_name("curse")=="Inutilizavel","categorias especiais")
 game.open_guide()
 check(game.inspector.get_child(0).name=="Guide","guia acessivel no menu")
 game.change_guide_page(1)
 check(game.guide_page==1,"navegacao do guia")
 game.handle_back()
 check(game.phase=="menu" and game.inspector.get_child_count()==0,"fechar guia")

 game.open_settings("menu")
 game.set_economy_mode()
 check(game.fps_limit==30 and not game.ambient_particles and not game.card_motion,"modo economico")
 game.load_settings()
 check(Engine.max_fps==30 and FileAccess.file_exists("user://settings.cfg"),"configuracao persistida")
 game.confirm_cards = false
 game.toggle_setting("confirm_cards")
 game.confirm_cards = false
 game.load_settings()
 check(game.confirm_cards,"confirmacao de carta persistida")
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
  var forecast_state: Dictionary = game.read_checkpoint()
  game.open_guide()
  game.change_guide_page(2)
  game.handle_back()
  check(game.read_checkpoint()==forecast_state,"guia nao altera checkpoint "+hero)
  var old_focus: int = game.focus_bonus
  var old_block: int = game.enemy_block
  var old_bleed: int = game.bleed
  var old_hp: int = game.enemy_hp
  var old_relics: Array = game.relics.duplicate()
  var old_first: bool = game.first_damage_used
  game.focus_bonus = 3
  game.enemy_block = 5
  game.bleed = 4
  game.enemy_hp = 20
  game.relics.assign(["fang"])
  game.first_damage_used = false
  check(game.direct_damage_value(game.card_data("rupture"))==20,"formula ruptura com foco e presa "+hero)
  check(game.card_forecast(game.card_data("rupture")).contains("15 dano real"),"previsao desconta escudo "+hero)
  check(game.card_forecast(game.card_data("arcane")).contains("14 dano real"),"previsao perfurante "+hero)
  check(game.focus_bonus==3 and game.bleed==4 and not game.first_damage_used,"previsao sem consumir modificadores "+hero)
  game.focus_bonus = old_focus
  game.enemy_block = old_block
  game.bleed = old_bleed
  game.enemy_hp = old_hp
  game.relics.assign(old_relics)
  game.first_damage_used = old_first
  var before_preview: Array = game.hand.duplicate()
  var before_energy: int = game.energy
  var before_rng: int = game.rng.state
  game.open_card_preview(0)
  check(game.inspector.get_child(0).name=="CardPreview" and not game.hud.visible,"carta ampliada "+hero)
  game.change_card_preview(1)
  check(game.preview_index==1,"navegar cartas "+hero)
  game.handle_back()
  check(game.hand==before_preview and game.energy==before_energy and game.rng.state==before_rng,"cancelar sem alterar partida "+hero)
  for i in range(game.hand.size()):
   if game.card_data(game.hand[i]).cost>0:
    game.energy = 0
    game.open_card_preview(i)
    await game.confirm_card_preview()
    check(game.hand==before_preview and game.energy==0 and game.preview_index==i,"impedir carta sem energia "+hero)
    game.close_inspection()
    game.energy = before_energy
    break
  var played: bool = false
  for i in range(game.hand.size()):
   if game.card_data(game.hand[i]).cost<=game.energy:
    game.open_card_preview(i)
    await game.confirm_card_preview()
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
 # Novas variantes: seleciona uma sala da categoria correta, grava e retoma.
 for enemy in ["hunter","acolyte","executioner"]:
  game.show_hero_selection()
  game.choose_hero("warrior")
  game.stage = 2
  game.route_history.assign([1,1,game.route_rows[2].find(game.enemy_room(enemy))])
  game.start_battle(enemy)
  check(game.enemy_id==enemy and game.enemy_max==game.encounter_health(enemy,2,7),"nova variante "+enemy)
  check(game.save_checkpoint(),"gravar variante "+enemy)
  game.save_and_menu()
  game.resume_run()
  check(game.phase=="combat" and game.enemy_id==enemy,"retomar variante "+enemy)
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
 # Expedição completa com fixture deterministica: combate real de carta,
 # vitoria, recompensa, compra, evento, descanso e chefe. HP inimigo
 # reduzido somente no teste para nao confundir regressao com balanceamento.
 await test_backup_recovery()
 await test_full_route()
 # Perfil deve premiar exatamente uma vez um resultado.
 var result: Dictionary = game.progress.record_result("smoke-test-id","warrior",7,7,true,0,0)
 var xp: int = game.progress.data.xp
 game.progress.record_result("smoke-test-id","warrior",7,7,true,0,0)
 check(not result.is_empty() and xp==260 and game.progress.data.xp==xp,"perfil sem XP duplicado")
 game.progress.load_profile()
 check(game.progress.data.wins==2 and game.progress.data.xp==260,"perfil recuperado")
 game.queue_free()
 await process_frame
 for path in TEST_PATHS:
  if FileAccess.file_exists(path):
   DirAccess.remove_absolute(path)
 print("CARD_ROGUE_SMOKE: %d checks, %d failures" % [checks,failures])
 quit(1 if failures>0 else 0)


func test_full_route() -> void:
 game.show_hero_selection()
 game.choose_hero("warrior")
 # Dois eventos nas colunas permitidas e rota pela faixa central.
 game.route_rows = [["rest","blood","demon"],["blood","event","demon"],["blood","rest","demon"],["blood","demon","event"],["blood","event","demon"],["blood","rest","demon"],["wizard"]]
 # Colunas 3 e 4 nao podem ter dois eventos; a coluna 3 e elite.
 game.route_rows[3] = ["blood","demon","rest"]
 check(game.save_checkpoint(),"fixture de rota completa valida")
 var previous_wins: int = game.progress.data.wins
 var previous_xp: int = game.progress.data.xp
 for column in range(7):
  check(game.phase=="route" and game.stage==column,"rota etapa %d" % (column+1))
  if game.phase!="route":
   return
  var index: int = 0 if column==6 else 1
  game.select_room(index)
  await process_frame
  if game.phase=="combat":
   # Mantem o baralho e a mao validos; troca uma carta se necessario.
   var strike_index: int = game.hand.find("strike")
   if strike_index<0:
    var draw_index: int = game.draw_pile.find("strike")
    if draw_index<0:
     check(false,"fixture precisa de Golpe")
     return
    var previous: String = game.hand[0]
    game.hand[0] = game.draw_pile[draw_index]
    game.draw_pile[draw_index] = previous
    strike_index = 0
   game.enemy_hp = 1
   game.enemy_block = 0
   await game.play_card(strike_index)
   if column==6:
    check(game.phase=="finished" and game.stage==7,"vitoria final real")
    check(game.progress.data.wins==previous_wins+1 and game.progress.data.xp==previous_xp+130,"XP de expedicao completa")
    check(not FileAccess.file_exists("user://expedition.save"),"checkpoint removido apos vitoria")
    game.show_menu()
    return
   check(game.phase=="reward","recompensa etapa %d" % (column+1))
   if game.phase!="reward":
    return
   var old_deck_size: int = game.deck.size()
   var chosen: String = game.reward_options[0]
   game.open_inspection("deck")
   game.take_reward(chosen)
   check(game.phase=="reward" and game.deck.size()==old_deck_size,"recompensa bloqueada pela consulta")
   game.close_inspection()
   game.take_reward(chosen)
   game.take_reward(chosen)
   check(game.phase=="route" and game.deck.size()==old_deck_size+1,"recompensa unica")
   if column==0:
    game.gold = 100
    game.open_shop()
    check(game.phase=="shop","mercador disponivel")
    var before_stock: int = game.deck.size()
    game.buy_shop_card(0)
    game.buy_shop_card(0)
    check(game.deck.size()==before_stock+1 and game.gold==80,"compra unica")
    game.save_and_menu()
    game.resume_run()
    check(game.phase=="shop" and game.shop_stock[0]=="" and game.gold==80,"estoque preservado ao retomar")
    game.leave_shop()
  elif game.phase=="event":
   var old_stage: int = game.stage
   game.resolve_event(false)
   game.resolve_event(false)
   check(game.phase=="event_result" and game.stage==old_stage+1,"evento aplicado uma vez")
   game.save_and_menu()
   game.resume_run()
   check(game.phase=="event_result","resultado de evento recuperado")
   game.finish_event()
  else:
   check(game.phase=="route" and game.stage==column+1,"descanso avancou etapa")
  check(not game.read_checkpoint().is_empty(),"checkpoint apos etapa %d" % (column+1))
  await process_frame
 check(false,"expedicao nao terminou")


func test_backup_recovery() -> void:
 game.show_hero_selection()
 game.choose_hero("warrior")
 game.select_room(game.route_rows[0].find("blood"))
 await process_frame
 var original: Dictionary = game.read_checkpoint()
 if original.is_empty():
  check(false,"checkpoint para recuperacao")
  return
 game.gold += 5
 check(game.save_checkpoint(),"gravar segunda versao para backup")
 check(game.read_checkpoint_file(game.SAVE_BACKUP)==original,"backup contem estado anterior da mesma expedicao")
 # Um Variant valido, mas com esquema invalido, simula arquivo inutilizavel.
 var bad: FileAccess = FileAccess.open(game.SAVE_PATH,FileAccess.WRITE)
 if bad == null:
  check(false,"fixture de salvamento invalido")
  return
 bad.store_var({"version":-1},false)
 bad.close()
 check(game.read_checkpoint()==original and game.recovered_checkpoint,"recuperar checkpoint anterior")
 game.show_menu()
 game.resume_run()
 check(game.phase=="combat" and game.gold==original.gold and game.hand==original.hand,"retomar combate recuperado")
 check(game.read_checkpoint_file(game.SAVE_PATH)==original,"principal reparado apos retomar")
 # O backup nao deve reaparecer se a partida for encerrada.
 game.clear_checkpoint()
 check(not FileAccess.file_exists(game.SAVE_PATH) and not FileAccess.file_exists(game.SAVE_BACKUP),"limpar principal e backup")
 game.show_menu()
 game.show_hero_selection()
 game.choose_hero("warrior")
 game.gold += 1
 game.save_checkpoint()
 var abandoned_id: String = game.run_id
 game.show_hero_selection()
 game.choose_hero("mage")
 check(game.run_id!=abandoned_id and not FileAccess.file_exists(game.SAVE_BACKUP),"nova expedicao descarta backup antigo")
 game.clear_checkpoint()
 game.show_menu()
