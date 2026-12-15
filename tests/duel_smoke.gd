extends SceneTree
const DuelEngine = preload("res://scripts/duel/engine.gd")
const Catalog = preload("res://scripts/duel/cards.gd")
const AI = preload("res://scripts/duel/ai.gd")
const Champions = preload("res://scripts/duel/champions.gd")
const Missions = preload("res://scripts/duel/missions.gd")
const Tower = preload("res://scripts/duel/tower.gd")
const Campaign = preload("res://scripts/duel/campaign.gd")
var checks: int = 0
var failures: int = 0

func _initialize() -> void:
 call_deferred("run")

func check(ok: bool, name: String) -> void:
 checks += 1
 if not ok:
  failures += 1
  printerr("FAIL: "+name)

func fixture() -> RefCounted:
 var game = DuelEngine.new()
 game.setup(Catalog.DECKS.warrior,Catalog.DECKS.mage,123)
 return game

func run() -> void:
 test_champions()
 test_collection()
 test_towers()
 test_tactics()
 test_playback_events()
 test_new_cards()
 test_enemy_profiles()
 test_tower_rewards()
 test_missions()
 test_actions_and_status()
 test_tactical_expansion()
 test_boss_powers()
 test_defensive_expansion()
 test_campaign_data()
 test_specialty_preservation()
 test_full_catalog_legality()
 test_combat_visual_routes()
 test_explicit_combos()
 test_extra_fusions()
 test_deck_fusion_recipes()
 test_fusion_visuals()
 test_card_faces()
 test_arena_pose()
 test_combat_motion()
 test_visual_presentation()
 test_composed_card_assets()
 test_bundled_actors()
 test_boss_visuals()
 test_duel_audio()
 test_duel_music()
 test_tutorial()
 test_deck_analysis()
 test_training()
 test_tactical_planning()
 test_duel_history()
 test_result_receipt()
 test_grimoire()
 test_attribute_preview()
 test_balance_audit()
 test_balance_experiment()
 test_mage_balance_preset()
 test_reaction_cadence()
 test_energy_lifetime()
 await test_mage_balance_ui()
 await test_attribute_ui()
 await test_campaign_flow()
 await test_lab_ui()
 var game = fixture()
 check(game.sides[0].hand.size()==5 and game.sides[1].hand.size()==5,"cinco cartas iniciais")
 var second = fixture()
 check(second.sides[0].hand==game.sides[0].hand,"embaralhamento deterministico")
 game.sides[0].hand = ["strike","strike","guard","dodge","heavy"]
 check(game.play(0,0) and game.sides[1].hp==65,"ataque aplica dano")
 check(not game.play(0,0) and game.sides[0].energy==2,"segundo ataque proibido sem gastar")
 check(game.play(0,1) and game.sides[0].field.size()==1,"prepara guarda")
 check(not game.play(1,0),"fora do turno")
 check(game.end_turn(0) and game.sides[1].energy==3 and game.sides[1].hand.size()==5,"abertura igual")
 game.sides[1].hand = ["strike","heavy"]
 check(game.play(1,0) and game.sides[0].hp==72,"guarda reage ao ataque")
 check(game.sides[0].field.is_empty(),"reacao consumida")
 var remaining: int = game.sides[0].hand.size()
 game.end_turn(1)
 check(game.sides[0].energy==4 and game.sides[0].hand.size()==remaining+1,"acumula energia e preserva mao")
 game.sides[0].hand = ["dodge","ward","vengeance","guard"]
 game.sides[0].energy = 20
 check(game.play(0,0) and game.play(0,0) and game.play(0,0),"tres reacoes")
 check(not game.play(0,0) and game.sides[0].field.size()==3,"quarto espaco bloqueado")
 game.end_turn(0)
 game.end_turn(1)
 check(game.sides[0].field.size()==2 and game.sides[0].field[0].remaining==2 and game.sides[0].field[1].remaining==0,"expiracao e persistencia")
 check(game.sides[0].energy==9,"limite energia")
 game = fixture()
 game.sides[0].hand = ["double_cut","heavy","arcane"]
 game.sides[0].energy = 4
 check(not game.play(0,0) and not game.play(0,0,2),"fusao exige material valido")
 check(game.play(0,0,1) and game.sides[1].hp==47 and game.sides[0].energy==0 and game.sides[0].hand==["arcane"] and game.sides[0].attacked,"duas cartas uma jogada")
 check(not game.play(0,0),"sem ataque adicional")
 game = fixture()
 game.sides[0].hand = ["heavy"]
 game.sides[1].field = [{"id":"dodge","remaining":1}]
 check(game.play(0,0) and game.sides[1].hp==72,"esquiva cancela ataque pesado")
 game = fixture()
 game.sides[0].hp = 5
 game.sides[0].hand = ["strike"]
 game.sides[1].field = [{"id":"riposte","remaining":2}]
 check(game.play(0,0) and game.winner==1 and game.sides[1].hp==72,"contra-ataque letal interrompe golpe")
 game = fixture()
 var view: Dictionary = game.view_for(0)
 check(not view.opponent.has("hand") and not view.opponent.has("field") and not view.opponent.has("draw"),"IA nao recebe cartas ocultas")
 var finished: int = 0
 for seed_value in range(20):
  game = DuelEngine.new()
  game.setup(Catalog.DECKS.warrior,Catalog.DECKS.mage,seed_value)
  for t in range(100):
   if game.winner!=-1:
    break
   var actor: int = game.active
   for action in range(10):
    var plan: Dictionary = AI.choose_plan(game.view_for(actor))
    if int(plan.index)<0:
     break
    if not game.play(actor,int(plan.index),int(plan.partner)):
     check(false,"IA retornou jogada ilegal")
     break
    if game.winner!=-1:
     break
   if game.winner==-1:
    game.end_turn(actor)
  if game.winner!=-1:
   finished += 1
 check(finished==20,"vinte duelos IA contra IA terminam")
 print("CARD_ROGUE_DUEL: %d checks, %d failures" % [checks,failures])
 quit(0 if failures==0 else 1)

# A capacidade e um atributo; a energia atual existe apenas no motor do duelo.
func test_energy_lifetime() -> void:
 var game = DuelEngine.new()
 var attrs: Dictionary = {"energy":6}
 var setup_ok: bool = game.setup(Catalog.DECKS.warrior,Catalog.DECKS.mage,17,72,62,attrs)
 check(setup_ok and game.sides[0].energy==DuelEngine.ENERGY_GAIN and game.sides[0].cap==DuelEngine.ENERGY_LIMIT+2,"capacidade nao altera energia inicial")
 check(game.end_turn(0) and game.sides[1].energy==DuelEngine.ENERGY_GAIN,"primeiro turno rival nao duplica energia inicial")
 check(game.end_turn(1) and game.sides[0].energy==2*DuelEngine.ENERGY_GAIN,"energia acumula durante duelo")
 for i in range(3):
  game.end_turn(0)
  game.end_turn(1)
 check(game.sides[0].energy==game.sides[0].cap,"energia respeita capacidade")
 game.winner = 0
 check(game.setup(Catalog.DECKS.warrior,Catalog.DECKS.mage,18,72,62,attrs) and game.sides[0].energy==DuelEngine.ENERGY_GAIN and game.sides[1].energy==DuelEngine.ENERGY_GAIN,"novo duelo descarta energia acumulada")
 check(attrs=={"energy":6},"motor nao modifica atributo persistente")

func test_champions() -> void:
 var profile = Champions.new()
 profile.path = "user://champions-test-"+Crypto.new().generate_random_bytes(8).hex_encode()+".save"
 check(Champions.threshold(2)==200 and Champions.threshold(3)==500 and Champions.threshold(4)==900,"curva crescente")
 if not profile.create_champion(0,"warrior") or not profile.create_champion(1,"warrior"):
  check(false,"criar dois campeoes independentes")
  return
 var identity: String = profile.data.slots[0].id
 var other: String = profile.data.slots[1].id
 check(identity!=other,"identidades distintas da mesma classe")
 check(not profile.allocate(0,"vitality",identity),"sem pontos livres")
 for i in range(5):
  check(profile.record_duel(0,identity,"test-"+str(i),true,false)==40,"XP de vitoria "+str(i))
 check(profile.record_duel(0,identity,"test-4",true,false)==0 and profile.data.slots[0].xp==200,"sem premio duplicado")
 check(Champions.available(profile.data.slots[0])==1,"ponto no nivel 2")
 check(profile.allocate(0,"vitality",identity),"investimento permanente")
 check(not profile.allocate(0,"strength",identity),"nao ultrapassa pontos")
 check(profile.data.slots[1].xp==0 and profile.data.slots[1].attributes.vitality==0,"outro campeao intacto")
 check(not profile.delete_champion(0,other),"identidade incorreta nao apaga")
 var loaded = Champions.new()
 loaded.path = profile.path
 check(loaded.load_profile() and loaded.data.slots[0].attributes.vitality==1,"atributos persistidos")
 var attrs: Dictionary = Champions.empty_attributes()
 for key in Champions.ATTRS:
  attrs[key] = 6
 var game = DuelEngine.new()
 game.setup(Catalog.DECKS.warrior,Catalog.DECKS.mage,42,72,62,attrs)
 check(game.sides[0].max_hp==90 and game.sides[0].cap==11,"vida e capacidade")
 check(game.effective_card(0,"strike").hits[0]==10 and game.effective_card(0,"arcane").hits[0]==10,"forca e inteligencia")
 check(game.effective_card(0,"guard").value==14 and game.effective_card(0,"renewal").value==14,"defesa e cura")
 check(game.effective_card(0,"dodge").duration==3 and game.effective_card(0,"riposte").value==15,"agilidade e astucia")
 check(game.effective_card(0,"double_cut").hits[0]==19 and game.sides[0].bonuses.critical==12,"tecnica e precisao")
 check(loaded.delete_champion(0,identity) and loaded.data.slots[0].is_empty() and loaded.data.slots[1].id==other,"apagar somente um campeao")
 check(loaded.create_champion(0,"mage") and loaded.data.slots[0].xp==0 and loaded.data.slots[0].id!=identity,"recriar do zero")
 DirAccess.remove_absolute(profile.path)
 if FileAccess.file_exists(profile.path+".tmp"):
  DirAccess.remove_absolute(profile.path+".tmp")

func test_collection() -> void:
 check(Champions.MAX_LEVEL==25 and Champions.level_for(999999)==25,"limite de nivel 25")
 check(Champions.threshold(25)==32400,"XP maximo")
 var profile = Champions.new()
 profile.path = "user://collection-test-"+Crypto.new().generate_random_bytes(8).hex_encode()+".save"
 for hero in Catalog.DECKS:
  check(Catalog.valid_deck(Catalog.DECKS[hero],hero,profile.data.collection),"baralho inicial "+hero)
 if not profile.create_champion(0,"warrior") or not profile.create_champion(1,"mage"):
  check(false,"criar campeoes para loja")
  return
 var identity: String = profile.data.slots[0].id
 var other_deck: Array = profile.data.slots[1].deck.duplicate()
 check(profile.data.gold==250 and not profile.buy_card("arcane_barrage"),"saldo insuficiente")
 check(profile.buy_card("precision_cut") and profile.data.gold==0 and profile.data.collection.precision_cut==1,"compra debita e concede copia")
 check(not profile.buy_card("precision_cut"),"sem saldo nao compra")
 var draft: Array = profile.data.slots[0].deck.duplicate()
 draft[0] = "precision_cut"
 check(profile.save_deck(0,identity,draft),"salva baralho customizado")
 check(profile.data.slots[1].deck==other_deck,"baralhos independentes")
 var invalid: Array = draft.duplicate()
 invalid[1] = "precision_cut"
 check(not profile.save_deck(0,identity,invalid),"nao usa copia que nao possui")
 invalid = draft.duplicate()
 invalid.pop_back()
 check(not profile.save_deck(0,identity,invalid),"exige vinte cartas")
 var collection: Dictionary = profile.data.collection.duplicate()
 collection.arcane_barrage = 1
 invalid = draft.duplicate()
 invalid[0] = "arcane_barrage"
 check(not Catalog.valid_deck(invalid,"warrior",collection),"exclusividade de classe")
 check(profile.record_duel(0,identity,"shop-test",true,false)==40 and profile.data.gold==80,"premio de ouro")
 check(profile.record_duel(0,identity,"shop-test",true,false)==0 and profile.data.gold==80,"nao duplica ouro")
 var loaded = Champions.new()
 loaded.path = profile.path
 check(loaded.load_profile() and loaded.data.collection.precision_cut==1 and loaded.data.slots[0].deck==draft,"colecao e baralho persistidos")
 check(loaded.delete_champion(0,identity) and loaded.data.collection.precision_cut==1 and loaded.data.gold==80,"apagar campeao preserva colecao")
 var legacy: Dictionary = profile.data.duplicate(true)
 legacy.version = 1
 legacy.erase("gold")
 legacy.erase("collection")
 for entry in legacy.slots:
  entry.erase("deck")
 legacy.slots[0].xp = 40000
 var migrated: Variant = profile.migrate_v1(legacy)
 check(migrated!=null and migrated.slots[0].xp==32400 and migrated.slots[0].id==identity,"migra XP e identidade")
 if migrated!=null:
  legacy.slots[0].attributes.strength = 15
  legacy.slots[0].attributes.intelligence = 10
  check(profile.migrate_v1(legacy)==null,"nao apaga pontos antigos acima do teto")
 DirAccess.remove_absolute(profile.path)
 if FileAccess.file_exists(profile.path+".tmp"):
  DirAccess.remove_absolute(profile.path+".tmp")

func test_towers() -> void:
 check(Tower.MONSTERS.size()==9,"nove modelos de monstros")
 for id in ["eye","goblin","mushroom","skeleton"]:
  var sample: Dictionary = Tower.encounter(1,id,0,25)
  check(not sample.is_empty() and sample.deck.size()==20,"novo monstro "+id)
  var total: int = 0
  for point in sample.attributes.values():
   total += int(point)
  check(total<=24,"orcamento de atributos "+id)
 var profile = Champions.new()
 profile.path = "user://tower-test-"+Crypto.new().generate_random_bytes(8).hex_encode()+".save"
 check(profile.data.unlocked==["warrior","mage"],"duas classes gratuitas")
 check(not profile.create_champion(0,"hunter") and not profile.buy_champion("renegade") and not profile.buy_champion("hunter"),"classes bloqueadas")
 if not profile.create_champion(0,"warrior"):
  check(false,"criar campeao para torre")
  return
 var identity: String = profile.data.slots[0].id
 check(profile.record_duel(0,identity,"skip",true,false,3,3)==-1,"torre bloqueada")
 for number in range(1,4):
  var expanded_route: Array = Campaign.route(number)
  var route: Array = []
  var start: int = Campaign.chapter_start(number)
  for floor in range(expanded_route.size()):
   if Campaign.reward_tower(start+floor)==number:
    route.append(expanded_route[floor])
  check(expanded_route.size()==10 and route.size()==4 and route[3]=="boss" and route[0]!=route[1] and route[1]!=route[2] and route[0]!=route[2],"rota original distinta "+str(number))
  check(expanded_route==Campaign.route(number),"rota deterministica")
  for floor_index in range(4):
   var encounter: Dictionary = Tower.encounter(number,route[floor_index],floor_index,10)
   var game = DuelEngine.new()
   check(game.setup(Catalog.DECKS.warrior,encounter.deck,42,72,encounter.hp,{},encounter.attributes),"encontro valido")
   var id: String = "tower-%d-%d" % [number,floor_index]
   check(profile.record_duel(0,identity,id,true,false,number,floor_index)>0,"premio do encontro")
  check(profile.data.tower_cleared==number,"progresso da torre")
 check(profile.data.unlocked.has("renegade"),"premio da terceira torre")
 var balance: int = profile.data.gold
 check(profile.record_duel(0,identity,"tower-3-3",true,false,3,3)==0 and profile.data.gold==balance,"chefe nao duplica premio")
 check(profile.buy_champion("hunter") and profile.data.gold==balance-1500,"compra campeao")
 check(not profile.buy_champion("hunter"),"nao compra duas vezes")
 check(profile.create_champion(1,"hunter"),"cria classe desbloqueada")
 var hunter_id: String = profile.data.slots[1].id
 check(profile.delete_champion(1,hunter_id) and profile.create_champion(1,"hunter"),"recria sem pagar novamente")
 var loaded = Champions.new()
 loaded.path = profile.path
 check(loaded.load_profile() and loaded.data.tower_cleared==3 and loaded.data.unlocked.has("renegade") and loaded.data.unlocked.has("hunter"),"desbloqueios persistidos")
 var legacy: Dictionary = profile.data.duplicate(true)
 legacy.version = 2
 legacy.erase("unlocked")
 legacy.erase("tower_cleared")
 var migrated: Variant = profile.migrate_v2(legacy)
 check(migrated!=null and migrated.unlocked.has("hunter") and migrated.tower_cleared==0,"migra classe antiga sem apagar")
 DirAccess.remove_absolute(profile.path)
 if FileAccess.file_exists(profile.path+".tmp"):
  DirAccess.remove_absolute(profile.path+".tmp")

func test_tactics() -> void:
 var game = fixture()
 game.sides[0].hand = ["strike","guard","heavy"]
 check(game.play(0,0),"ataque para historico publico")
 var observation: Dictionary = game.view_for(1)
 check(observation.opponent.attack_history.total==1 and observation.opponent.attack_history.heavy==0,"historico observa ataque revelado")
 observation.opponent.attack_history.total = 99
 check(game.view_for(1).opponent.attack_history.total==1,"historico nao muta motor")
 game = fixture()
 game.sides[0].hand = ["strike","strike","strike","guard","guard","guard","heavy"]
 var before: int = game.sides[0].draw.size()
 game.draw(0)
 check(game.sides[0].hand.size()==7 and game.sides[0].draw.size()==before-1 and game.sides[0].discard.size()==1,"compra excedente descartada")
 game.sides[0].draw.clear()
 var life: int = game.sides[0].hp
 game.draw(0)
 check(game.sides[0].hp==life-2,"fadiga mesmo com mao cheia")
 game = fixture()
 game.sides[0].hand = ["strike","heavy","guard"]
 game.sides[0].energy = 3
 game.sides[1].hp = 10
 check(AI.choose(game.view_for(0))==1,"prioriza ataque letal sem armadilhas")
 game.sides[0].attacked = true
 var choice: int = AI.choose(game.view_for(0))
 check(choice==-1 or choice==2,"IA nao recomenda segundo ataque")
 game.sides[0].hand = ["guard","renewal","riposte"]
 game.sides[0].field = [{"id":"guard","remaining":1},{"id":"riposte","remaining":2},{"id":"renewal","remaining":2}]
 check(AI.choose(game.view_for(0))==-1,"IA respeita tres reacoes")

func test_playback_events() -> void:
 var game = fixture()
 game.sides[0].hand = ["double_cut","heavy"]
 game.sides[0].energy = 4
 game.sides[1].field = [{"id":"guard","remaining":1}]
 check(game.play(0,0,1),"fusao com reacao")
 check(game.events.size()==3,"uma declaracao, uma reacao, um impacto")
 if game.events.size()==3:
  var impact: Dictionary = game.events[2]
  check(game.events[0].type=="attack" and game.events[0].material=="heavy" and game.events[1].type=="reaction","revela duas cartas juntas")
  check(impact.type=="damage" and impact.hit_count==1 and impact.blocked==8 and impact.amount==17 and impact.hp_after==55,"bloqueio resolve uma vez")
 game = fixture()
 game.sides[0].hand = ["heavy"]
 game.sides[1].field = [{"id":"dodge","remaining":1}]
 game.play(0,0)
 check(game.events.size()==3 and game.events[-1].type=="interrupted" and game.events[-1].reason=="dodge" and game.sides[1].hp==72,"esquiva sem impacto ficticio")
 game = fixture()
 game.sides[0].hand = ["strike"]
 game.sides[0].hp = 5
 game.sides[1].field = [{"id":"riposte","remaining":2}]
 game.play(0,0)
 check(game.events.size()==4 and game.events[2].source==1 and game.events[2].hp_after==0 and game.events[-1].reason=="counter" and game.winner==1,"contra-ataque letal interrompe")
 game = fixture()
 game.sides[0].hand = ["guard"]
 game.play(0,0)
 check(game.events.size()==1 and game.events[0].type=="prepared" and not game.events[0].has("id"),"preparo nao revela identidade")
 game = fixture()
 game.sides[0].draw.clear()
 game.sides[0].hp = 1
 game.draw(0)
 check(game.events[-1].amount==1 and game.events[-1].hp_after==0,"fadiga exibe dano real")

func test_lab_ui() -> void:
 var lab = load("res://duel_lab.tscn").instantiate()
 lab.profile.path = "user://lab-ui-test-"+Crypto.new().generate_random_bytes(8).hex_encode()+".save"
 lab.animate_motion = false
 root.add_child(lab)
 await process_frame
 if not lab.profile.create_champion(0,"warrior"):
  check(false,"criar campeao de teste da interface")
  lab.queue_free()
  return
 lab.start_campaign(0)
 lab.begin_encounter(0)
 lab.game.sides[0].hand = ["strike","heavy","double_cut","guard","riposte","renewal","fusion_vengeful_defense"]
 lab.game.sides[0].energy = 1
 lab.tutorial_enabled = true
 lab.tutorial_progress.clear()
 lab.render()
 await process_frame
 await process_frame
 check(lab.screen_scroll.vertical_scroll_mode==ScrollContainer.SCROLL_MODE_AUTO,"combate permite recuperar controles por rolagem")
 check(lab.ARENAS.size()==10,"dez cenarios carregados")
 for texture in lab.ARENAS:
  check(texture!=null and texture.get_width()>0 and texture.get_height()>0,"textura de cenario valida")
 var backdrop: TextureRect = lab.arena_layer.get_child(0)
 check(backdrop.texture==lab.ARENAS[0],"cenario do capitulo correto")
 if backdrop.size.y>0.0:
  check(is_equal_approx(backdrop.size.x/backdrop.size.y,backdrop.texture.get_width()/float(backdrop.texture.get_height())),"cenario sem deformacao")

 var minimum: Vector2 = lab.root.get_combined_minimum_size()
 check(minimum.x<=1232,"campo nao exige rolagem horizontal da tela inteira")
 check(minimum.y>0 and lab.screen_scroll.get_v_scroll_bar()!=null,"campo tem fallback vertical")
 print("CARD_ROGUE_LAYOUT: root=",minimum," viewport=",lab.size)
 for child in lab.root.get_children():
  if child is Control:
   print("CARD_ROGUE_LAYOUT: ",child.get_class()," min=",child.get_combined_minimum_size()," size=",child.size)
 check(minimum.y<=704,"combate cabe na altura logica de 720")
 check(lab.root.get_node("ReactionFields").get_combined_minimum_size().y<=80,"duas zonas de reação compactas")
 check(lab.root.find_child("CombatResources",true,false).get_combined_minimum_size().y<=60,"recursos em faixa unica compacta")
 check(lab.root.find_child("EndTurn",true,false).get_global_rect().end.y<=lab.size.y,"encerrar turno visivel sem rolagem")
 check(lab.hand_scroll.get_global_rect().end.y<=lab.size.y,"mao permanece visivel")
 check(is_instance_valid(lab.root.find_child("DuelHistory",true,false)),"historico acessivel no combate")
 for label in lab.arena_hp_texts+lab.energy_labels+lab.status_labels:
  check(label.autowrap_mode==TextServer.AUTOWRAP_OFF,"HUD nao quebra palavras em colunas estreitas")
  check(label.size.x>=100,"HUD tem largura legivel")
 var hand_width: float = lab.HAND_CARD_SIZE.x*7+lab.HAND_CARD_GAP*6
 check(hand_width<=1232,"sete cartas cabem na largura logica")
 check(lab.hand_scroll.horizontal_scroll_mode==ScrollContainer.SCROLL_MODE_AUTO and lab.hand_scroll.vertical_scroll_mode==ScrollContainer.SCROLL_MODE_DISABLED,"mao rolavel horizontalmente")
 var hand: HBoxContainer = lab.hand_scroll.get_child(0)
 check(hand.get_child_count()==7 and hand.alignment==BoxContainer.ALIGNMENT_CENTER,"sete cartas reais centralizadas")
 for tile in hand.get_children():
  check(tile is Button and tile.custom_minimum_size.x>=140 and tile.custom_minimum_size.y>=176,"carta inteira e alvo de toque")
  var face: Control = tile.get_node("CardFace")
  check(face.size.x>=140 and face.size.y>=176 and face.mouse_filter==Control.MOUSE_FILTER_IGNORE,"face cabe no alvo de toque")
  for child in face.get_children():
   if child is Control:
    check(child.get_rect().end.x<=face.size.x+0.1 and child.get_rect().end.y<=face.size.y+0.1,"elemento dentro da carta "+str(child.name))
 check(hand.get_child(0).get_node("CardFace/Energy").text=="1 EN","energia visivel sem abrir carta")
 check(lab.tutorial_button.text.begins_with("Dica:") and hand.get_child(0).get_meta("tutorial_recommended",false),"tutorial destaca exemplo legal")
 var tutorial_before: Dictionary = lab.game.sides[0].duplicate(true)
 lab.show_tutorial_help()
 check(is_instance_valid(lab.card_preview) and lab.card_preview.has_node("TutorialPanel"),"guia contextual abre sem sair do duelo")
 lab.enemy_turn()
 check(lab.game.active==0 and lab.game.sides[0]==tutorial_before,"guia bloqueia comandos mas nao altera duelo")
 lab.show_tutorial_example(lab.tutorial_hint.duplicate(true))
 check(lab.preview_id=="strike" and lab.tutorial_progress.get("inspect",false) and lab.game.sides[0]==tutorial_before,"exemplo abre apenas inspecao")
 lab.close_preview()
 lab.tutorial_enabled = false
 lab.refresh_tutorial_hint()
 check(lab.tutorial_button.text=="Como jogar" and not hand.get_child(0).get_meta("tutorial_recommended",false),"desligar dicas preserva ajuda manual")
 lab.tutorial_enabled = true
 lab.refresh_tutorial_hint()
 for tile in hand.get_children():
  var face: Control = tile.get_node("CardFace")
  check(face.get_node("Main").get_rect().end.y<=face.get_node("Detail").position.y+0.1 and face.get_node("Detail").get_rect().end.y<=face.get_node("Footer").position.y+0.1,"indicadores da carta sem sobreposicao")
 check(lab.arena_actors[0].position.x<lab.arena_layer.size.x*0.5 and lab.arena_actors[1].position.x>lab.arena_layer.size.x*0.5,"combatentes em lados distintos")
 check(lab.arena_bars.size()==2 and lab.arena_hp_texts.size()==2 and lab.arena_turn_label.text=="SEU TURNO","vida e turno visiveis no HUD superior")
 check(lab.root.get_node("CombatResources").is_ancestor_of(lab.arena_bars[0]) and not lab.arena_layer.is_ancestor_of(lab.arena_bars[0]),"barras de vida nao cobrem a arena")
 check(lab.root.find_child("CombatResources",true,false) is HBoxContainer and lab.energy_bars.size()==2,"HUD agrupa energia de cada combatente")
 check(lab.energy_bars[0].max_value==float(lab.game.sides[0].cap) and lab.energy_bars[0].value==float(lab.game.sides[0].energy),"medidor usa capacidade e energia reais")
 var hud_snapshot: Dictionary = lab.game.sides[0].duplicate(true)
 lab.update_energy(0,3)
 check(lab.energy_bars[0].value==3 and lab.energy_labels[0].text.contains("3/"),"energia atualiza durante reproducao")
 check(lab.game.sides[0]==hud_snapshot,"medidor nao altera motor")
 lab.update_energy(0,int(lab.game.sides[0].energy))
 check(lab.root.find_child("EndTurn",true,false) is Button and lab.root.find_child("TurnBudget",true,false) is Label,"acao principal e limites visiveis")
 check(lab.hand_summary.text.contains("jogável") or lab.hand_summary.text.contains("jogáveis"),"mao indica pares fisicos jogaveis")
 lab.update_arena_health(0,31)
 check(lab.arena_bars[0].value==31 and lab.arena_hp_texts[0].text.contains("31/"),"vida da arena sincronizada")
 lab.update_arena_health(0,int(lab.game.sides[0].hp))
 lab.update_arena_turn(1)
 check(lab.arena_turn_label.text=="INIMIGO","turno inimigo visivel")
 lab.update_arena_turn(0)
 var before: Array = lab.game.sides[0].hand.duplicate()
 lab.confirm_preview(0,"strike")
 check(lab.game.sides[0].hand==before,"confirmacao sem modal nao joga carta")
 lab.show_card_preview(1,"heavy")
 check(is_instance_valid(lab.card_preview),"inspeciona carta sem energia")
 lab.confirm_preview(1,"heavy")
 check(lab.game.sides[0].hand==before and lab.game.sides[0].energy==1,"nao confirma carta bloqueada")
 lab.close_preview()
 check(not is_instance_valid(lab.card_preview),"fecha inspecao")
 lab.confirm_abandon()
 check(is_instance_valid(lab.abandon_dialog),"dialogo de abandono ativo")
 lab.enemy_turn()
 lab.play_card(0)
 check(lab.game.active==0 and lab.game.sides[0].hand==before,"dialogo bloqueia comandos")
 lab.close_abandon()
 check(not is_instance_valid(lab.abandon_dialog),"cancelamento libera comandos")
 lab.show_card_preview(0,"strike")
 lab.enemy_turn()
 check(lab.game.active==0 and lab.game.round_number==1,"inspecao bloqueia turno")
 lab.close_preview()
 check(lab.game.sides[0].hand==before and lab.game.sides[0].energy==1,"cancelar nao consome carta")
 lab.show_card_preview(0,"heavy")
 check(not is_instance_valid(lab.card_preview),"nao inspeciona ID obsoleto")
 lab.game.sides[0].energy = 4
 lab.show_card_preview(2,"double_cut")
 check(is_instance_valid(lab.fusion_confirm) and lab.fusion_confirm.disabled,"fusao exige segunda carta")
 lab.select_fusion_material(1)
 check(lab.preview_partner==1 and not lab.fusion_confirm.disabled,"material habilita confirmacao")
 check(lab.fusion_material_label.text==Catalog.DATA.heavy.name and lab.fusion_result_label.text==Catalog.fuse_cards("double_cut","heavy").name,"previa mostra os dois materiais e resultado")
 check(lab.fusion_result_kind.text=="ATAQUE" and lab.fusion_cost_label.text=="4 EN | Restam 0","previa mostra custo combinado")
 check(lab.fusion_choices[1].button_pressed,"material selecionado destacado")
 lab.close_preview()
 check(lab.game.sides[0].hand==before and lab.game.sides[0].energy==4,"cancelar preserva cartas e energia")
 lab.show_card_preview(3,"guard")
 check(not is_instance_valid(lab.fusion_confirm),"carta comum não inicia fusão")
 lab.close_preview()
 lab.show_card_preview(6,"fusion_vengeful_defense")
 check(is_instance_valid(lab.fusion_confirm) and lab.fusion_confirm.disabled and lab.card_preview.find_child("SealFusionPreview",true,false)!=null,"Iniciador abre seleção de três cartas")
 lab.select_seal_recipe(3,4)
 check(lab.fusion_result_label.text=="Defesa vingativa" and lab.fusion_result_kind.text=="ARMADILHA" and lab.fusion_cost_label.text=="3 EN | Restam 1","previa da armadilha com Selo")
 lab.select_seal_recipe(3,5)
 check(lab.fusion_result_label.text=="Defesa vingativa" and lab.fusion_choices[3*DuelEngine.HAND_LIMIT+4].button_pressed and not lab.fusion_choices.has(3*DuelEngine.HAND_LIMIT+5),"iniciador não ativa outra receita")
 lab.close_preview()
 check(lab.game.sides[0].hand==before and lab.game.sides[0].field.is_empty(),"previa de armadilha nao revela nem prepara")
 lab.game.sides[0].field = [{"id":"guard","material":"riposte","remaining":1}]
 lab.game.sides[1].field = [{"id":"action_heal","material":"guard","remaining":1}]
 lab.render()
 await process_frame
 await process_frame
 var own_slot: Node = lab.root.get_node("ReactionFields/OwnTraps/TrapSlot0")
 var enemy_slot: Node = lab.root.get_node("ReactionFields/EnemyTraps/TrapSlot0")
 check(own_slot is Button and own_slot.text.contains("Defesa vingativa"),"armadilha propria identificavel e tocavel")
 check(not (enemy_slot is Button) and enemy_slot.get_child(0).text=="? | Oculta","armadilha inimiga nao permite inspecao")
 check(lab.root.get_combined_minimum_size().y<=704,"campo com armadilha preparada cabe na tela")
 var full_hand: Array = lab.game.sides[0].hand.duplicate()
 lab.game.sides[0].hand = ["strike","heavy","guard"]
 lab.render()
 await process_frame
 await process_frame
 var short_hand: HBoxContainer = lab.hand_scroll.get_child(0)
 check(short_hand.get_child_count()==3,"mao reduzida nao apresenta cartas vazias")
 lab.game.sides[0].hand = full_hand
 lab.render()
 await process_frame
 await process_frame
 var state_before: Dictionary = lab.game.sides[0].duplicate(true)
 lab.show_prepared_reaction(0)
 check(is_instance_valid(lab.card_preview) and lab.card_preview.has_node("PreparedReaction"),"consulta de armadilha preparada abre painel")
 lab.enemy_turn()
 check(lab.game.active==0 and lab.game.sides[0]==state_before,"consulta bloqueia comandos sem consumir recursos")
 lab.close_preview()
 lab.game.sides[0].field.clear()
 lab.game.sides[1].field.clear()
 # Uma sugestao de fusao abre os dois materiais, mas so a confirmacao joga.
 lab.tutorial_progress = {"inspect":true,"attack":true,"action":true,"trap":true,"turn":true}
 lab.game.sides[0].hand = ["double_cut","heavy"]
 lab.game.sides[0].energy = 4
 lab.render()
 await process_frame
 check(lab.tutorial_hint.lesson=="fusion" and lab.tutorial_hint.partner==1,"guia encontra par compativel")
 check(lab.playable_fusion_pairs()==1 and lab.hand_summary.text.contains("1 par jogável"),"par de fusao contado uma vez")
 var fusion_before: Dictionary = lab.game.sides[0].duplicate(true)
 lab.show_tutorial_help()
 lab.show_tutorial_example(lab.tutorial_hint.duplicate(true))
 check(lab.preview_partner==1 and not lab.fusion_confirm.disabled and lab.game.sides[0]==fusion_before and not lab.tutorial_progress.has("fusion"),"exemplo de fusao nao executa")
 lab.close_preview()
 lab.play_card(0,0)
 check(lab.game.sides[0]==fusion_before and not lab.tutorial_progress.has("fusion"),"jogada invalida nao conclui licao")
 # Exercita o fluxo real de historia e combate de um chefe, sem mudar o save.
 lab.campaign_index = 9
 lab.prepare_campaign_scene()
 await process_frame
 var banner: Node = lab.root.find_child("BossIntroduction",true,false)
 check(is_instance_valid(banner),"apresentacao especial antes do chefe")
 lab.begin_encounter(0)
 await process_frame
 await process_frame
 check(is_instance_valid(lab.boss_power_label) and lab.boss_power_label.text=="PODER: DISPONIVEL","poder anunciado no combate")
 check(is_instance_valid(lab.boss_power_marker) and is_equal_approx(lab.boss_power_marker.position.x+lab.boss_power_marker.size.x*0.5,lab.arena_bars[1].size.x*0.5) and is_equal_approx(lab.boss_power_marker.size.y,lab.arena_bars[1].size.y),"marca visual de metade do HP")
 check(lab.arena_actors[1].has_node("BossSeal") and not lab.arena_actors[0].has_node("BossSeal"),"selo apenas no chefe")
 check(lab.root.get_combined_minimum_size().y<=704,"interface do chefe cabe na altura de referencia")
 var saved_power: bool = lab.game.enemy_power_used
 lab.update_boss_power_display(true)
 check(lab.boss_power_label.text=="PODER: USADO" and lab.boss_power_marker.modulate.a<0.5 and lab.game.enemy_power_used==saved_power,"indicador nao modifica motor")
 check(lab.arena_actors[1].get_node("BossSeal/PowerMarks").modulate.a<0.5,"selo indica poder consumido")
 lab.update_boss_power_display(false)
 check(lab.cached_vfx("__missing_test_asset__")==null and lab.vfx_cache.has("__missing_test_asset__"),"efeito ausente usa fallback seguro")
 lab.show_selection()
 check(lab.screen_scroll.vertical_scroll_mode==ScrollContainer.SCROLL_MODE_AUTO,"menus continuam rolaveis")
 var all_cards: Array = lab.filtered_cards("all")
 var attacks: Array = lab.filtered_cards("attack")
 var reactions: Array = lab.filtered_cards("reaction")
 check(all_cards.size()==Catalog.DATA.size() and attacks.size()+reactions.size()+lab.filtered_cards("action").size()==all_cards.size(),"filtros separam ataques e reacoes")
 check(lab.filtered_cards("exclusive").size()==Catalog.EXCLUSIVE.size(),"filtro de exclusivas")
 check(lab.page_limit(0)==0 and lab.page_limit(6)==0 and lab.page_limit(7)==1,"limites de paginacao")
 lab.open_deck_editor(0)
 var saved_deck: Array = lab.profile.data.slots[0].deck.duplicate()
 var first_id: String = lab.draft_deck[0]
 lab.remove_draft(first_id)
 check(lab.draft_deck.size()==19 and lab.profile.data.slots[0].deck==saved_deck,"remocao altera apenas rascunho")
 lab.set_filter("reaction",true)
 check(lab.draft_deck.size()==19 and lab.deck_page==0,"filtro preserva rascunho")
 lab.add_draft(first_id)
 check(lab.draft_deck.size()==20,"editor restaura copia permitida")
 var strategic_before: Array = lab.draft_deck.duplicate()
 lab.toggle_deck_analysis()
 await process_frame
 check(lab.deck_analysis_open and is_instance_valid(lab.root.find_child("DeckAnalysis",true,false)),"painel de analise abre")
 check(lab.deck_opening_cache.hands==15504,"analise usa todas as maos de 5 em 20")
 check(lab.draft_deck==strategic_before and lab.profile.data.slots[0].deck==saved_deck,"analise nao modifica baralho")
 check(is_instance_valid(lab.root.find_child("DeckComparison",true,false)),"painel compara baralho salvo e rascunho")
 var comparison_profile: Dictionary = lab.profile.data.duplicate(true)
 var comparison_hash: String = FileAccess.get_sha256(lab.profile.path)
 lab.remove_draft(first_id)
 check(lab.draft_deck.size()==19 and lab.root.find_child("RestoreSavedDraft",true,false) is Button,"rascunho incompleto pode restaurar o salvo")
 lab.restore_saved_draft()
 check(lab.draft_deck==saved_deck and lab.profile.data==comparison_profile and FileAccess.get_sha256(lab.profile.path)==comparison_hash,"restauracao altera apenas rascunho")
 var alternative: String = ""
 for id in Catalog.DATA:
  if id!=first_id and Catalog.allowed(id,"warrior") and lab.draft_deck.count(id)<mini(int(lab.profile.data.collection.get(id,0)),Catalog.copy_limit(id)):
   alternative = str(id)
   break
 check(not alternative.is_empty(),"colecao possui alternativa para comparar")
 if not alternative.is_empty():
  lab.remove_draft(first_id)
  lab.add_draft(alternative)
  check(lab.draft_deck.size()==20 and int(lab.saved_opening_cache.get("hands",0))==15504 and int(lab.deck_opening_cache.get("hands",0))==15504,"compara todas as maos dos dois baralhos completos")
  var saved_cache: Dictionary = lab.saved_opening_cache.duplicate(true)
  lab.set_filter("reaction",true)
  check(lab.saved_opening_cache==saved_cache and lab.profile.data==comparison_profile,"filtro preserva comparacao e perfil")
  lab.restore_saved_draft()
  check(lab.draft_deck==saved_deck and FileAccess.get_sha256(lab.profile.path)==comparison_hash,"reverte troca sem salvar")
 strategic_before = lab.draft_deck.duplicate()
 var cached_opening: Dictionary = lab.deck_opening_cache.duplicate(true)
 lab.set_filter("synergy",true)
 check(lab.deck_opening_cache==cached_opening and lab.deck_page==0,"filtro preserva analise")
 lab.set_filter("all",true)
 lab.apply_deck_search(Catalog.DATA[first_id].name)
 check(lab.filtered_cards("all","warrior",true).has(first_id) and lab.deck_page==0,"busca encontra carta por nome")
 lab.apply_deck_search("__nenhum_resultado__")
 check(lab.filtered_cards("all","warrior",true).is_empty(),"busca sem resultados")
 lab.apply_deck_search("")
 lab.change_deck_sort(2)
 var sorted_ids: Array = lab.filtered_cards("all","warrior",true)
 for i in range(1,sorted_ids.size()):
  check(int(Catalog.DATA[sorted_ids[i-1]].cost)<=int(Catalog.DATA[sorted_ids[i]].cost),"ordenacao por energia")
 lab.change_deck_sort(3)
 sorted_ids = lab.filtered_cards("all","warrior",true)
 for i in range(1,sorted_ids.size()):
  check(int(Catalog.DATA[sorted_ids[i-1]].cost)>=int(Catalog.DATA[sorted_ids[i]].cost),"ordenacao decrescente")
 lab.toggle_deck_analysis()
 check(not lab.deck_analysis_open and lab.draft_deck==strategic_before,"fechar analise preserva rascunho")
 var recipe_draft: Array = lab.draft_deck.duplicate()
 lab.toggle_deck_recipes()
 check(lab.deck_recipes_open and lab.draft_deck==recipe_draft,"consulta de receitas preserva rascunho")
 lab.toggle_deck_recipes()
 check(not lab.deck_recipes_open,"fecha consulta de receitas")
 lab.show_selection()
 check(lab.profile.data.slots[0].deck==saved_deck,"sair sem salvar preserva baralho")
 lab.show_shop()
 var gold_before: int = lab.profile.data.gold
 lab.set_filter("exclusive",false)
 check(lab.shop_page==0 and lab.profile.data.gold==gold_before,"filtro nao compra carta")
 lab.move_page(999,false)
 check(lab.shop_page==lab.page_limit(lab.filtered_cards("exclusive").size()),"pagina limitada")
 lab.show_champion_shop()
 check(lab.profile.data.gold==gold_before,"abrir loja nao compra campeao")
 lab.open_deck_editor(0)
 lab.draft_deck.reverse()
 var training_draft: Array = lab.draft_deck.duplicate()
 var grimoire_before: Dictionary = lab.profile.data.duplicate(true)
 var grimoire_file: String = FileAccess.get_sha256(lab.profile.path)
 lab.open_grimoire("editor","warrior")
 await process_frame
 await process_frame
 check(lab.screen_mode=="grimoire" and lab.grimoire_filters.hero=="warrior" and lab.root.find_child("GrimoireEntries",true,false).get_child_count()<=6,"grimorio paginado acessivel do editor")
 check(lab.root.get_combined_minimum_size().x<=1232,"grimorio cabe na largura logica")
 lab.apply_grimoire_search(Catalog.DATA.strike.name)
 lab.show_grimoire_card("strike")
 check(lab.screen_mode=="grimoire_card" and lab.grimoire_filters.query==Catalog.DATA.strike.name,"detalhe conserva busca")
 lab.leave()
 check(lab.screen_mode=="grimoire","esc retorna ao catalogo")
 lab.change_grimoire_tab("recipes")
 lab.apply_grimoire_search("__nenhum__")
 check(lab.grimoire_page==0 and lab.root.find_child("GrimoireEntries",true,false).get_child_count()==1,"filtro vazio")
 lab.leave()
 check(lab.draft_deck==training_draft and lab.profile.data==grimoire_before and FileAccess.get_sha256(lab.profile.path)==grimoire_file,"grimorio retorna ao rascunho sem gravar")
 var profile_before: Dictionary = lab.profile.data.duplicate(true)
 var file_before: String = FileAccess.get_sha256(lab.profile.path)
 var lessons_before: Dictionary = lab.tutorial_progress.duplicate(true)
 lab.open_training(0,true)
 check(lab.screen_mode=="training_setup" and lab.training_deck==training_draft,"treino usa rascunho sem salvar")
 var training_recipes: Array = lab.training_recipes()
 var choice: int = 0
 for i in range(training_recipes.size()):
  if training_recipes[i].first=="double_cut" and training_recipes[i].second=="heavy":
   choice = i+1
   break
 check(choice>0,"receita ofensiva no treino")
 lab.select_training_recipe(choice)
 lab.select_training_opponent(Catalog.DECKS.keys().find("hunter"))
 lab.select_training_style(1)
 lab.begin_training()
 await process_frame
 await process_frame
 check(lab.training_active and lab.screen_mode=="combat" and lab.tower_number==0 and lab.rival=="hunter" and lab.rival_style=="aggressive","treino usa rival e estilo escolhidos")
 check(lab.game.sides[0].hand.slice(0,2)==["double_cut","heavy"] and lab.game.sides[0].energy==4,"materiais e energia para exercicio")
 check(lab.root.get_combined_minimum_size().y<=704,"treinamento cabe na arena")
 var initial: Array = lab.game.sides.duplicate(true)
 var seed_value: int = lab.training_seed
 lab.restart_training(false)
 check(lab.game.sides==initial and lab.training_seed==seed_value,"reiniciar repete exatamente a mao")
 lab.game.sides[1].hp = 1
 await lab.play_card(0,1)
 check(lab.game.winner==0 and lab.result_saved and lab.earned_xp==0 and lab.earned_gold==0,"vitoria sem recompensa")
 var training_result: Dictionary = lab.public_duel_result()
 check(training_result.reward_state=="training" and training_result.receipt.is_empty() and training_result.fighters[1].direct_damage==1,"resultado de treino sem recibo")
 check(is_instance_valid(lab.root.find_child("DuelResult",true,false)) and not is_instance_valid(lab.root.find_child("ResultGain",true,false)),"treino tem tela de resultado sem premios")
 var history_before: Array = lab.game.sides.duplicate(true)
 var history_events: Array = lab.game.events.duplicate(true)
 var report: Dictionary = lab.public_duel_history()
 check(report.totals[0].fusions==1 and report.totals[1].damage==1 and report.rows[-1].title=="Vitória","historico da fusao real e resultado")
 lab.show_duel_history()
 await process_frame
 await process_frame
 check(is_instance_valid(lab.card_preview) and lab.card_preview.has_node("DuelHistoryPanel"),"historico disponivel apos vitoria")
 check(lab.history_body.find_child("HistoryScroll",true,false) is ScrollContainer,"historico rolavel")
 lab.select_history_filter(2)
 check(lab.history_filter=="health" and lab.history_body.find_child("HistoryEntries",true,false).get_child_count()==1,"filtro de dano na interface")
 lab.restart_training(false)
 check(lab.game.winner==0 and lab.game.sides==history_before,"modal bloqueia reiniciar treino")
 lab.close_preview()
 check(lab.game.events==history_events and lab.game.sides==history_before,"consultar historico nao modifica motor")
 check(lab.profile.data==profile_before and FileAccess.get_sha256(lab.profile.path)==file_before and lab.tutorial_progress==lessons_before,"vitoria nao grava perfil nem licoes")
 lab.next_campaign_scene()
 check(lab.training_active and lab.campaign_index==0,"treino nao continua campanha")
 lab.restart_training(true)
 check(lab.training_seed!=seed_value and lab.game.winner==-1 and lab.training_active,"nova mao reinicia exercicio")
 check(lab.result_receipt.is_empty() and lab.public_duel_result().is_empty() and not is_instance_valid(lab.root.find_child("DuelResult",true,false)),"novo duelo limpa resultado")
 check(lab.public_duel_history().rows.size()==1 and lab.history_filter=="all" and lab.history_page==0,"novo duelo limpa historico")
 var active_before: Array = lab.game.sides.duplicate(true)
 lab.show_duel_history()
 lab.enemy_turn()
 lab.play_card(0,1)
 check(lab.game.sides==active_before and lab.game.active==0,"historico bloqueia jogadas durante duelo")
 lab.close_preview()
 lab.game.round_number = 4
 lab.game.sides[0].damage_dealt = 20
 lab.game.sides[0].hp = 0
 lab.game.winner = 1
 lab.save_result()
 check(lab.result_saved and lab.earned_xp==0 and lab.profile.data==profile_before and FileAccess.get_sha256(lab.profile.path)==file_before,"derrota elegivel sem recompensa nem save")
 lab.retry_campaign_scene()
 check(lab.training_active and lab.screen_mode=="combat","treino nao retoma historia")
 lab.leave()
 check(not lab.training_active and lab.draft_deck==training_draft and lab.profile.data==profile_before,"retorna ao editor com rascunho")
 lab.open_training(0,false)
 check(lab.screen_mode=="training_setup" and lab.training_deck==saved_deck,"treino tambem usa baralho salvo")
 lab.begin_training()
 check(lab.training_active and lab.game.sides[0].hand.size()==5 and lab.game.sides[0].energy==3,"treino livre segue abertura normal")
 lab.confirm_abandon()
 check(is_instance_valid(lab.abandon_dialog),"confirmacao de saida do treino")
 lab.close_abandon()
 lab.exit_training()
 check(lab.screen_mode=="selection" and not lab.training_active and lab.profile.data==profile_before and FileAccess.get_sha256(lab.profile.path)==file_before,"saida nao altera save")
 lab.start_campaign(0)
 lab.begin_encounter(0)
 check(not lab.training_active and lab.tower_number>0 and not lab.duel_id.is_empty(),"campanha volta ao fluxo normal")
 var path: String = lab.profile.path
 lab.queue_free()
 await process_frame
 DirAccess.remove_absolute(path)
 if FileAccess.file_exists(path+".tmp"):
  DirAccess.remove_absolute(path+".tmp")

func test_new_cards() -> void:
 check(Catalog.DATA.size()==133 and Catalog.EXCLUSIVE.size()==75,"catalogo expandido")
 for id in Catalog.DATA:
  check(Catalog.RARITY.has(id) and not Catalog.describe(Catalog.DATA[id]).is_empty(),"metadados e descricao "+id)
 var game = fixture()
 game.sides[0].hand = ["shield_break"]
 game.sides[0].energy = 3
 game.sides[1].field = [{"id":"guard","remaining":1}]
 check(game.play(0,0) and game.sides[1].hp==60,"penetracao ignora oito de bloqueio")
 game = fixture()
 game.sides[0].hand = ["shield_break"]
 game.sides[0].energy = 3
 game.sides[1].field = [{"id":"dodge","remaining":1}]
 check(game.play(0,0) and game.sides[1].hp==72,"penetracao nao ignora esquiva")
 game = fixture()
 game.sides[0].hand = ["siphon"]
 game.sides[0].hp = 40
 game.sides[1].field = [{"id":"guard","remaining":1}]
 check(game.play(0,0) and game.sides[0].hp==41 and game.sides[1].hp==70,"cura calculada pelo dano real")
 game = fixture()
 game.sides[0].hand = ["arcane"]
 game.sides[1].energy = 8
 game.sides[1].field = [{"id":"mana_echo","remaining":2}]
 check(game.play(0,0) and game.sides[1].energy==9,"recuperacao respeita capacidade")
 game = fixture()
 game.sides[0].hand = ["heavy"]
 game.sides[0].energy = 3
 game.sides[1].field = [{"id":"hunter_disarm","remaining":3}]
 check(game.play(0,0) and game.sides[0].energy==0 and game.sides[1].hp==59,"dreno nao cancela ataque pago")
 game = fixture()
 game.sides[0].hand = ["strike"]
 game.sides[1].field = [{"id":"light_trap","remaining":2}]
 check(game.play(0,0) and game.sides[0].hp==64,"reacao a ataque nivel um")
 game = fixture()
 game.sides[0].hand = ["arcane"]
 game.sides[1].field = [{"id":"physical_ward","remaining":2}]
 check(game.play(0,0) and game.sides[1].hp==65 and game.sides[1].field.size()==1,"escudo fisico nao reage a magia")
 for id in Tower.MONSTERS:
  var encounter: Dictionary = Tower.encounter(3,id,1,10)
  check(encounter.deck.size()==20,"baralho avancado de monstro "+id)

 var expanded = fixture()
 expanded.sides[0].hand = ["quick_study","strike"]
 expanded.sides[0].draw = ["guard"]
 expanded.sides[0].energy = 0
 check(expanded.play(0,0) and expanded.sides[0].energy==0 and expanded.sides[0].hand.has("guard") and expanded.sides[0].action_used,"estudo rapido gratuito usa acao")
 expanded = fixture()
 expanded.sides[0].hand = ["double_cut","heavy"]
 expanded.sides[0].energy = 4
 expanded.sides[1].field = [{"id":"mage_frost_seal","remaining":3}]
 check(expanded.play(0,0,1) and expanded.sides[1].hp==72 and expanded.sides[0].hand.is_empty(),"selo cancela fusao")
 expanded = fixture()
 expanded.sides[0].hand = ["hunter_crippling_shot"]
 expanded.sides[0].energy = 3
 check(expanded.play(0,0) and expanded.sides[1].statuses.has("bleed") and expanded.sides[1].statuses.bleed.remaining==3,"flecha serrilhada aplica sangramento")
 expanded = fixture()
 expanded.sides[0].hand = ["renegade_bloodbrand"]
 expanded.sides[0].energy = 5
 expanded.sides[0].hp = 40
 check(expanded.play(0,0) and expanded.sides[0].hp==50 and expanded.sides[1].hp==58,"marca rubra cura dano real")
 for id in ["warrior_hammerfall","warrior_second_wind","mage_frost_seal","mage_astral_reading","hunter_crippling_shot","hunter_reserve","samurai_crosscut","samurai_stillness","renegade_bloodbrand","renegade_dark_bargain","quick_study","silent_guard"]:
  var card: Dictionary = Catalog.DATA[id]
  check(card.cost>=0 and card.cost<=9 and Catalog.price(id)>0,"energia e preco validos "+id)

 var mechanics = fixture()
 mechanics.sides[0].hand = ["warrior_execution"]
 mechanics.sides[1].hp = 24
 check(mechanics.play(0,0) and mechanics.sides[1].hp==3,"execucao no limite de um terco")
 mechanics = fixture()
 mechanics.sides[0].hand = ["renegade_sacrifice"]
 mechanics.sides[0].hp = 8
 check(not mechanics.play(0,0),"sacrificio nao pode matar")
 mechanics.sides[0].hp = 20
 check(mechanics.play(0,0) and mechanics.sides[0].hp==12 and mechanics.sides[0].energy==5,"sacrificio converte HP em energia")
 mechanics = fixture()
 mechanics.sides[0].hand = ["mage_channel"]
 check(mechanics.play(0,0) and mechanics.sides[0].energy==2,"energia ao acertar")
 mechanics = fixture()
 mechanics.sides[0].hand = ["mage_channel"]
 mechanics.sides[1].field = [{"id":"ward","remaining":3}]
 check(mechanics.play(0,0) and mechanics.sides[0].energy==0,"bloqueio total impede recarga")
 mechanics = fixture()
 mechanics.sides[0].hand = ["warrior_rend_guard"]
 mechanics.sides[0].energy = 4
 mechanics.sides[1].field = [{"id":"ward","remaining":3}]
 check(mechanics.play(0,0) and mechanics.sides[1].field.is_empty(),"ruptura remove reacao nao ativada")
 mechanics = fixture()
 mechanics.sides[0].hand = ["field_regeneration"]
 mechanics.sides[0].hp = 50
 check(mechanics.play(0,0) and mechanics.sides[0].hp==50,"regeneracao nao cura imediatamente")
 mechanics.end_turn(0)
 mechanics.end_turn(1)
 check(mechanics.sides[0].hp==53 and mechanics.sides[0].regen_ticks==2,"regeneracao no inicio do turno")
 mechanics = fixture()
 mechanics.sides[0].hand = ["hunter_opportunist"]
 mechanics.sides[1].statuses = {"burn":{"damage":1,"remaining":2,"source":0}}
 check(mechanics.play(0,0) and mechanics.sides[1].hp==52,"dano oportunista")

 var final_cards = fixture()
 final_cards.sides[0].hand = ["warrior_iron_march"]
 final_cards.sides[1].field = [{"id":"guard","remaining":1}]
 check(final_cards.play(0,0) and final_cards.sides[1].hp==61 and final_cards.sides[0].energy==1,"marcha perfura e recupera energia")
 final_cards = fixture()
 final_cards.sides[0].hand = ["mage_shattered_prism","arcane"]
 final_cards.sides[0].energy = 5
 final_cards.sides[1].field = [{"id":"physical_ward","remaining":2},{"id":"physical_ward","remaining":2}]
 check(final_cards.play(0,0,1) and final_cards.sides[1].field.is_empty() and final_cards.sides[1].hp==53,"fusao prisma remove duas reacoes")
 final_cards = fixture()
 final_cards.sides[0].hand = ["hunter_dawn_arrow"]
 final_cards.sides[1].hp = 24
 check(final_cards.play(0,0) and final_cards.sides[1].hp==11,"flecha da alvorada executa")
 final_cards = fixture()
 final_cards.sides[0].hand = ["samurai_steel_discipline","strike"]
 check(final_cards.play(0,0) and final_cards.play(0,0) and final_cards.sides[1].hp==59,"disciplina fortalece ataque")
 final_cards = fixture()
 final_cards.sides[0].hand = ["renegade_void_reap","arcane"]
 final_cards.sides[0].energy = 5
 final_cards.sides[0].hp = 40
 final_cards.sides[1].statuses = {"burn":{"damage":1,"remaining":1,"source":0}}
 check(final_cards.play(0,0,1) and final_cards.sides[0].hp==51 and final_cards.sides[1].hp==49,"fusao ceifa aproveita condicao e cura")
 final_cards = fixture()
 final_cards.sides[0].hand = ["restoring_ritual"]
 final_cards.sides[0].hp = 40
 check(final_cards.play(0,0) and final_cards.sides[0].hp==57,"ritual recupera vida")
 for id in ["warrior_crown_bastion","warrior_iron_march","mage_shattered_prism","mage_restoring_seal","hunter_dawn_arrow","hunter_venom_ambush","samurai_steel_discipline","samurai_echo_blade","renegade_last_blood","renegade_void_reap","watchful_guard","restoring_ritual"]:
  check(Catalog.DATA.has(id) and Catalog.price(id)>0 and Catalog.copy_limit(id)>0,"carta final registrada "+id)

func test_enemy_profiles() -> void:
 check(Tower.PROFILES.size()==12,"doze perfis de adversarios")
 var signatures: Dictionary = {}
 var collection: Dictionary = {}
 for id in Catalog.DATA:
  collection[id] = Catalog.copy_limit(id)
 for key in Tower.PROFILES:
  var spec: Dictionary = Tower.PROFILES[key]
  var sorted: Array = spec.deck.duplicate()
  sorted.sort()
  var signature: String = str(sorted)
  check(not signatures.has(signature),"baralho exclusivo do adversario "+key)
  signatures[signature] = true
  check(AI.STYLES.has(spec.style),"estilo valido "+key)
  check(Catalog.valid_deck(spec.deck,spec.hero,collection),"baralho base valido "+key)
 for tower in range(1,4):
  for id in Tower.MONSTERS.keys()+["boss"]:
   var floor_index: int = 3 if id=="boss" else 0
   for level_value in [1,5,25]:
    var encounter: Dictionary = Tower.encounter(tower,id,floor_index,level_value)
    check(Catalog.valid_deck(encounter.deck,encounter["class"],collection),"baralho escalonado "+id)
    var game = DuelEngine.new()
    game.setup(Catalog.DECKS.warrior,encounter.deck,42,72,encounter.hp,{},encounter.attributes)
    game.end_turn(0)
    var plan: Dictionary = AI.choose_plan(game.view_for(1),encounter.style)
    check(int(plan.index)==-1 or (game.fusion_reason(1,int(plan.index),int(plan.partner)).is_empty() if int(plan.partner)>=0 else game.invalid_reason(1,int(plan.index)).is_empty()),"jogada legal do perfil "+id)
 var game = fixture()
 game.sides[0].hand = ["guard","heavy","strike"]
 game.sides[0].energy = 3
 game.sides[1].hp = 6
 for style in AI.STYLES:
  check(AI.choose(game.view_for(0),style)==2,"finalizacao economica "+style)
 game.sides[1].field = [{"id":"guard","remaining":1}]
 var view: Dictionary = game.view_for(0)
 check(AI.guaranteed_lethal(view.own,view.opponent)==-1,"reacao oculta impede certeza")
 check(not view.own.has("weights"),"perfil nao altera estado publico")

func test_tower_rewards() -> void:
 var profile = Champions.new()
 profile.path = "user://tower-reward-test-"+Crypto.new().generate_random_bytes(8).hex_encode()+".save"
 if not profile.create_champion(0,"warrior"):
  check(false,"cria campeao para recompensas")
  return
 var identity: String = profile.data.slots[0].id
 check(profile.record_duel(0,identity,"locked-challenge",true,false,1,3,true)==-1,"desafio exige torre concluida")
 for tower in range(1,4):
  var reward: String = Champions.TOWER_REWARDS[tower]
  var old_count: int = int(profile.data.collection.get(reward,0))
  for floor_index in range(4):
   check(profile.record_duel(0,identity,"clear-%d-%d" % [tower,floor_index],true,false,tower,floor_index)>0,"vitoria normal")
   if floor_index<3:
    check(int(profile.data.collection.get(reward,0))==old_count,"sem premio antes do chefe")
  check(profile.data.tower_rewards.has(tower) and int(profile.data.collection[reward])==old_count+1,"carta de primeira conclusao")
  check(profile.record_duel(0,identity,"repeat-%d" % tower,true,false,tower,3)>0 and int(profile.data.collection[reward])==old_count+1,"repeticao nao duplica carta")
 check(profile.data.unlocked.has("renegade"),"premio de campeao preservado")
 var candidate: Dictionary = profile.data.duplicate(true)
 candidate.collection.precision_cut = Catalog.copy_limit("precision_cut")
 check(profile.write_profile(candidate),"prepara colecao cheia para teste")
 var gold_before: int = profile.data.gold
 check(profile.record_duel(0,identity,"challenge-1",true,false,1,3,true)>0,"premio de desafio")
 check(profile.data.challenges.has(1) and profile.data.gold==gold_before+200+100+Catalog.price("precision_cut"),"copia no limite vira ouro")
 var repeat_gold: int = profile.data.gold
 check(profile.record_duel(0,identity,"challenge-1",true,false,1,3,true)==0 and profile.data.gold==repeat_gold,"salvamento repetido nao duplica recompensa")
 check(profile.record_duel(0,identity,"challenge-repeat-1",true,false,1,3,true)>0 and profile.data.gold==repeat_gold+200,"desafio concluido nao concede bonus novamente")
 check(profile.record_duel(0,identity,"challenge-2-loss",false,true,2,3,true)==-1,"derrota nao concede desafio")
 check(profile.record_duel(0,identity,"challenge-2",true,false,2,3,true)>0 and profile.data.collection.physical_ward==1,"carta do desafio 2")
 check(profile.record_duel(0,identity,"challenge-3",true,false,3,3,true)>0 and profile.data.collection.last_stand==1,"carta lendaria do desafio 3")
 check(Champions.challenge_met(1,8,1,72,0) and not Champions.challenge_met(1,9,72,72,0),"limite de rodadas")
 check(Champions.challenge_met(2,5,36,72,0) and not Champions.challenge_met(2,5,35,72,0),"limite de HP")
 check(Champions.challenge_met(3,5,20,72,2) and not Champions.challenge_met(3,5,20,72,3),"limite de reacoes")
 var loaded = Champions.new()
 loaded.path = profile.path
 check(loaded.load_profile() and loaded.data.tower_rewards.size()==3 and loaded.data.challenges.size()==3,"conquistas sobrevivem ao reload")
 var legacy: Dictionary = profile.data.duplicate(true)
 legacy.version = 3
 legacy.erase("tower_rewards")
 legacy.erase("challenges")
 var migrated: Variant = profile.migrate_v3(legacy)
 check(migrated!=null and migrated.tower_cleared==3 and migrated.unlocked.has("renegade") and migrated.collection==profile.data.collection and migrated.gold==profile.data.gold and migrated.tower_rewards.is_empty() and migrated.challenges.is_empty(),"migracao conserva economia e progresso")
 DirAccess.remove_absolute(profile.path)
 if FileAccess.file_exists(profile.path+".tmp"):
  DirAccess.remove_absolute(profile.path+".tmp")

func test_missions() -> void:
 var profile = Champions.new()
 profile.path = "user://mission-test-"+Crypto.new().generate_random_bytes(8).hex_encode()+".save"
 check(Missions.DATA.size()==12 and Missions.ready_count(profile.data)==0,"missoes iniciais")
 check(Missions.progress(profile.data,"collector_20")==profile.data.collection.size()-2,"Iniciadores iniciais não antecipa recompensa de coleção")
 check(not profile.claim_mission("first_win") and not profile.claim_mission("invalid"),"nao resgata meta incompleta")
 if not profile.create_champion(0,"warrior"):
  check(false,"cria campeao para missoes")
  return
 var identity: String = profile.data.slots[0].id
 check(profile.record_duel(0,identity,"loss",false,true)==10 and profile.data.stats.wins==0,"derrota nao conta vitoria")
 check(profile.record_duel(0,identity,"first",true,false)==40 and profile.data.stats.wins==1,"primeira vitoria")
 check(profile.record_duel(0,identity,"first",true,false)==0 and profile.data.stats.wins==1,"repeticao imediata nao conta")
 var gold_before: int = profile.data.gold
 check(Missions.ready(profile.data,"first_win") and profile.claim_mission("first_win"),"resgate liberado")
 check(profile.data.gold==gold_before+100 and not profile.claim_mission("first_win"),"ouro e resgate atomicos")
 check(profile.record_duel(0,identity,"tower-win",true,false,1,0)>0 and profile.data.stats.tower_wins==1 and profile.data.stats.wins==2,"vitoria em torre")
 var candidate: Dictionary = profile.data.duplicate(true)
 candidate.slots[0].xp = Champions.threshold(5)
 candidate.stats.peak_level = 5
 check(profile.write_profile(candidate) and Missions.ready(profile.data,"level_5"),"meta de nivel")
 check(profile.delete_champion(0,identity) and Missions.ready(profile.data,"level_5"),"apagar campeao preserva maior nivel")
 var loaded = Champions.new()
 loaded.path = profile.path
 check(loaded.load_profile() and loaded.data.claimed_missions.has("first_win") and loaded.data.stats.wins==2 and loaded.data.stats.peak_level==5,"missoes persistem")
 check(not loaded.claim_mission("first_win"),"resgate nao duplica apos carregar")
 var legacy: Dictionary = profile.data.duplicate(true)
 legacy.version = 4
 legacy.erase("stats")
 legacy.erase("claimed_missions")
 var migrated: Variant = profile.migrate_v4(legacy)
 check(migrated!=null and migrated.gold==profile.data.gold and migrated.collection==profile.data.collection and migrated.stats.wins==0,"migra sem inventar vitorias")
 candidate = profile.data.duplicate(true)
 candidate.claimed_missions.append("first_win")
 check(not profile.valid_profile(candidate),"rejeita resgate duplicado")
 DirAccess.remove_absolute(profile.path)
 if FileAccess.file_exists(profile.path+".tmp"):
  DirAccess.remove_absolute(profile.path+".tmp")

func test_actions_and_status() -> void:
 var game = fixture()
 game.sides[0].hand = ["action_focus","strike","strike","action_heal"]
 check(game.play(0,0) and game.sides[0].energy==2 and not game.sides[0].attacked,"acao nao gasta ataque")
 check(game.play(0,0) and game.sides[1].hp==61 and game.sides[0].focus==0,"foco aumenta apenas proximo ataque")
 check(not game.play(0,0) and not game.play(0,1),"segundo ataque e segunda acao proibidos")
 game.end_turn(0)
 game.end_turn(1)
 check(game.sides[0].energy==4 and not game.sides[0].action_used,"renova acao e soma tres energia")
 game = fixture()
 game.sides[0].hand = ["action_draw"]
 game.sides[0].draw = ["strike","guard"]
 check(game.play(0,0) and game.sides[0].hand.size()==2 and game.sides[0].draw.is_empty() and game.sides[0].hp==72,"compra imediata sem fadiga extra")
 game = fixture()
 game.sides[0].hand = ["action_heal"]
 game.sides[0].hp = 70
 check(game.play(0,0) and game.sides[0].hp==72,"cura nao excede maximo")
 game = fixture()
 game.sides[0].hand = ["venom_dart"]
 check(game.play(0,0) and game.sides[1].hp==63 and game.sides[1].statuses.poison.remaining==2,"veneno aplicado no impacto")
 game.end_turn(0)
 check(game.sides[1].hp==59 and game.sides[1].statuses.poison.remaining==1,"primeiro pulso no turno da vitima")
 game.end_turn(1)
 game.end_turn(0)
 check(game.sides[1].hp==55 and game.sides[1].statuses.is_empty(),"segundo pulso e expiracao")
 game = fixture()
 game.sides[0].hand = ["venom_dart"]
 game.sides[1].field = [{"id":"iron_guard","remaining":1}]
 check(game.play(0,0) and game.sides[1].hp==72 and game.sides[1].statuses.is_empty(),"bloqueio total impede efeito")
 var profile = Champions.new()
 var legacy: Dictionary = profile.data.duplicate(true)
 legacy.version = 5
 for id in ["action_heal","action_draw","action_focus","burning_bolt","venom_dart","bleeding_cut"]:
  legacy.collection.erase(id)
 var migrated: Variant = profile.migrate_v5(legacy)
 check(migrated!=null and migrated.collection.has("action_focus") and migrated.gold==legacy.gold,"migra cartas iniciais novas sem cobrar")


func test_campaign_data() -> void:
 check(Campaign.SCENES.size()==Campaign.TOTAL and Campaign.TOTAL==100 and Campaign.CHAPTERS.size()==10,"cem cenas da campanha")
 check(Campaign.LOCATIONS.size()==10 and Campaign.ACCENTS.size()==10,"identidade dos dez capitulos")
 for chapter_index in range(Campaign.CHAPTERS.size()):
  check(Campaign.arena(Campaign.chapter_start(chapter_index+1))==chapter_index,"cenario unico do capitulo "+str(chapter_index+1))
 check(Campaign.chapter_size(4)==10 and Campaign.chapter_size(5)==10 and Campaign.chapter_size(6)==10,"capitulos ampliados")
 check(Campaign.migrate_checkpoint(15)==33 and Campaign.legacy_index(33)==-1 and Campaign.migrate_checkpoint(16)==40 and Campaign.migrate_checkpoint(40)==100,"migracao dos checkpoints antigos")
 for number in range(4,7):
  check(Campaign.chapter_size(number)==10,"dez duelos por capitulo ampliado")
 for number in range(7,11):
  check(Campaign.chapter_size(number)==10,"dez duelos por capitulo final")
 check(Campaign.V8_NEXT.size()==47 and Campaign.V8_NEXT[46]==100,"mapeamento v8")
 check(Campaign.V9_NEXT.size()==55 and Campaign.V9_NEXT[54]==100,"mapeamento v9")
 check(Campaign.V10_NEXT.size()==61 and Campaign.V10_NEXT[60]==100,"mapeamento v10")
 check(Campaign.V11_NEXT.size()==69 and Campaign.V11_NEXT[68]==100,"mapeamento v11")
 for number in range(1,4):
  check(Campaign.chapter_size(number)==10,"prologo completo")
 check(Campaign.required_towers(9)==0 and Campaign.required_towers(10)==1 and Campaign.required_towers(19)==1 and Campaign.required_towers(20)==2 and Campaign.required_towers(29)==2 and Campaign.required_towers(30)==3,"desbloqueios somente apos chefes")
 check(Campaign.V12_NEXT.size()==75 and Campaign.V12_NEXT[74]==100,"mapeamento v12")
 check(Campaign.V13_NEXT.size()==81 and Campaign.V13_NEXT[80]==100,"mapeamento v13")
 check(Campaign.V14_NEXT.size()==89 and Campaign.V14_NEXT[88]==100,"mapeamento v14")
 check(Campaign.recap(0).is_empty() and Campaign.recap(20)==str(Campaign.scene(19).after),"resumo ao retomar sem revelar cenas futuras")

 var seen: Array = []
 var collection: Dictionary = {}
 for id in Catalog.DATA:
  collection[id] = Catalog.copy_limit(id)
 for i in range(Campaign.TOTAL):
  var number: int = Campaign.chapter(i)
  var floor_index: int = Campaign.floor_index(i)
  var id: String = Campaign.route(number)[floor_index]
  var story: Dictionary = Campaign.scene(i)
  check(not story.title.is_empty() and not story.intro.is_empty() and not story.after.is_empty(),"cena completa")
  for level_value in [1,5,25]:
   var encounter: Dictionary = Tower.story_encounter(i,level_value)
   check(not encounter.is_empty() and Catalog.valid_deck(encounter.deck,encounter["class"],collection),"baralho valido da historia "+str(i))
   var encounter_preview: Dictionary = Tower.public_preview(encounter)
   var preview_engine = DuelEngine.new()
   var setup_ok: bool = preview_engine.setup(Catalog.DECKS.warrior,encounter.deck,42,72,encounter.hp,{},encounter.attributes,encounter.power)
   check(setup_ok and int(encounter_preview.hp)==int(preview_engine.sides[1].max_hp),"vida publica corresponde ao combate "+str(i))
   check(encounter_preview.size()==2 and not str(encounter_preview.tip).is_empty(),"previsao publica sem dados ocultos "+str(i))
   var unadjusted: Dictionary = Tower.story_encounter(i,level_value,false)
   if Tower.STORY_BALANCE.has(i):
    var spec: Dictionary = Tower.STORY_BALANCE[i]
    var expected_encounter: Dictionary = unadjusted.duplicate(true)
    expected_encounter.hp = maxi(1,roundi(float(unadjusted.hp)*float(spec.hp_percent)/100.0))
    for key in expected_encounter.attributes:
     expected_encounter.attributes[key] = roundi(float(unadjusted.attributes[key])*float(spec.attr_percent)/100.0)
    check(encounter==expected_encounter,"ajuste localizado preserva baralho e poder "+str(i))
   else:
    check(encounter==unadjusted,"confronto nao ajustado preservado "+str(i))
   if i>=Campaign.PROLOGUE_TOTAL:
    var pool: Array = Tower.TACTICAL_CARDS[encounter["class"]]
    var chosen: Array = pool.duplicate() if number>=7 else [pool[i%2]]
    if number>=9:
     chosen.append("quick_study" if i%2==0 else "silent_guard")
    if number>=7:
     var advanced: Array = Tower.ADVANCED_CARDS[encounter["class"]]
     chosen.append(advanced[i%2])
     if number>=9:
      chosen.append(advanced[1-i%2])
      chosen.append("field_regeneration" if i%2==0 else "desperate_reserve")
    for tactical_id in chosen:
     check(encounter.deck.has(tactical_id),"carta tatica presente "+str(i)+" "+str(tactical_id))
   if Campaign.legacy_index(i)<0 or Campaign.legacy_index(i)>=28:
    for id_new in story.specialties:
     check(encounter.deck.has(id_new),"especialidade presente "+str(i)+" "+str(id_new))
  if Campaign.reward_tower(i)>0 and id!="boss":
   check(not seen.has(id),"monstro distinto no prologo")
   seen.append(id)
 check(seen.size()==Tower.MONSTERS.size(),"todos os monstros no prologo")
 check(Campaign.reward_tower(29)==3 and Campaign.reward_floor(29)==3 and Campaign.reward_tower(30)==0 and Campaign.reward_floor(30)==-1 and Campaign.reward_tower(1)==0,"premios originais separados dos novos capitulos")
 check(Campaign.next_challenge([])==1 and Campaign.next_challenge([1,2])==3 and Campaign.next_challenge([1,2,3])==0,"desafios extras seguem ordem")
 check(Campaign.scene(-1).is_empty() and Campaign.scene(Campaign.TOTAL).is_empty(),"limites da historia")

func test_campaign_flow() -> void:
 var lab = load("res://duel_lab.tscn").instantiate()
 lab.profile.path = "user://campaign-test-"+Crypto.new().generate_random_bytes(8).hex_encode()+".save"
 root.add_child(lab)
 await process_frame
 if not lab.profile.create_champion(0,"warrior"):
  check(false,"cria campeao para campanha")
  lab.queue_free()
  return
 lab.show_selection()
 var identity: String = lab.profile.data.slots[0].id
 check(lab.profile.record_duel(0,identity,"skip",true,false,1,1,false,1)==-1,"nao pula duelo da campanha")
 lab.start_challenge(0)
 check(lab.screen_mode=="selection","desafio apenas apos historia")
 var hub_progress: Node = lab.root.find_child("HubProgress",true,false)
 check(hub_progress is ProgressBar and hub_progress.value==0 and hub_progress.max_value==Campaign.TOTAL,"hub mostra checkpoint confirmado")
 check(lab.root.find_child("HubNextEncounter",true,false).text.contains(str(Campaign.scene(0).title)),"hub indica somente proximo confronto")
 check(lab.root.find_child("HubCampaign0",true,false) is Button and lab.root.find_child("HubServices",true,false) is HBoxContainer,"hub organiza campanha e servicos")
 var hub_before: Dictionary = lab.profile.data.duplicate(true)
 var hub_hash: String = FileAccess.get_sha256(lab.profile.path)
 check(lab.root.find_child("HubRoster",true,false) is HBoxContainer and lab.root.find_child("HubSlot1",true,false) is Button,"dois espacos acessiveis no hub")
 var hub_resources: Node = lab.root.find_child("HubChampionResources",true,false)
 check(hub_resources is Label and hub_resources.text==("%d HP máximos" % Champions.BASE_HP.warrior),"hub mostra somente vida maxima sem energia do duelo")
 lab.switch_hub_slot(1)
 check(lab.hub_slot==1 and lab.root.find_child("HubCreate1",true,false) is Button and not is_instance_valid(lab.root.find_child("HubCampaign0",true,false)),"espaco vazio tem criacao sem iniciar campanha")
 lab.switch_hub_slot(0)
 check(lab.hub_slot==0 and lab.root.find_child("HubCampaign0",true,false) is Button,"retorno ao campeao original")
 check(lab.profile.data==hub_before and FileAccess.get_sha256(lab.profile.path)==hub_hash,"navegacao no hub nao altera perfil")
 await process_frame
 await process_frame
 check(lab.root.get_combined_minimum_size().x<=1232,"hub sem rolagem horizontal")
 lab.start_campaign(0)
 check(lab.screen_mode=="story" and lab.campaign_index==0 and lab.tower_route[0]=="goblin","primeira cena fixa")
 var story_hp = lab.root.find_child("StoryEnemyHP",true,false)
 var story_tip = lab.root.find_child("StoryTacticalTip",true,false)
 var first_preview: Dictionary = Tower.public_preview(Tower.story_encounter(0,lab.tower_level))
 check(story_hp is Label and story_hp.text==("Vida inicial: %d HP" % int(first_preview.hp)),"vida real visivel antes do duelo")
 check(story_tip is Label and story_tip.text==str(first_preview.tip),"orientacao tatica visivel")
 var prepare_button = lab.root.find_child("StoryPrepareDeck",true,false)
 var prepare_shop = lab.root.find_child("StoryPrepareShop",true,false)
 check(prepare_button is Button and prepare_shop is Button,"acessos diretos a preparacao")
 var prep_before: Dictionary = lab.profile.data.duplicate(true)
 var prep_hash: String = FileAccess.get_sha256(lab.profile.path)
 lab.open_story_preparation("editor")
 check(lab.screen_mode=="deck_editor" and lab.editor_slot==0 and lab.draft_deck==prep_before.slots[0].deck,"abre editor do campeao selecionado")
 lab.remove_draft(str(lab.draft_deck[0]))
 lab.leave()
 check(lab.screen_mode=="story" and lab.campaign_index==0 and lab.preparation_context.is_empty(),"descartar volta ao mesmo confronto")
 check(lab.profile.data==prep_before and FileAccess.get_sha256(lab.profile.path)==prep_hash,"descartar preserva perfil")
 lab.open_story_preparation("shop")
 check(lab.screen_mode=="card_shop","loja direta da historia")
 lab.purchase_card("action_cleanse")
 lab.leave()
 check(lab.screen_mode=="card_shop" and not lab.preparation_context.is_empty(),"cancelar compra volta a loja")
 lab.leave()
 check(lab.screen_mode=="story" and lab.campaign_index==0 and lab.profile.data==prep_before and FileAccess.get_sha256(lab.profile.path)==prep_hash,"loja nao compra nem avanca automaticamente")
 lab.open_story_preparation("editor")
 lab.draft_deck.reverse()
 var prepared_deck: Array = lab.draft_deck.duplicate()
 lab.commit_deck()
 check(lab.screen_mode=="story" and lab.campaign_index==0 and lab.profile.data.slots[0].deck==prepared_deck,"salvar baralho retorna ao confronto")
 check(int(lab.profile.data.campaign_step)==0 and int(lab.profile.data.gold)==int(prep_before.gold),"preparacao nao concede progresso ou ouro")
 check(lab.root.find_child("StoryPractice",true,false) is Button,"treino do confronto disponivel")
 check(lab.root.find_child("StoryEvolve",true,false) is Button and lab.root.find_child("StoryAttributePoints",true,false).text=="0 pontos livres","evolucao acessivel na preparacao")
 var practice_before: Dictionary = lab.profile.data.duplicate(true)
 var practice_hash: String = FileAccess.get_sha256(lab.profile.path)
 var practice_enemy: Dictionary = Tower.story_encounter(0,lab.tower_level)
 lab.open_story_preparation("training")
 check(lab.screen_mode=="training_setup" and lab.training_story_step==0,"preparacao de treino real")
 lab.select_training_opponent(0)
 lab.select_training_recipe(1)
 lab.begin_training()
 check(lab.training_active and lab.campaign_index==0 and lab.rival_name==practice_enemy.name and lab.rival_style==practice_enemy.style,"treino usa adversario e estilo da historia")
 var practice_cards: Array = lab.game.sides[1].hand+lab.game.sides[1].draw
 practice_cards.sort()
 var expected_cards: Array = practice_enemy.deck.duplicate()
 expected_cards.sort()
 check(practice_cards==expected_cards and int(lab.game.sides[1].max_hp)==int(Tower.public_preview(practice_enemy).hp),"treino usa baralho e HP reais")
 var practice_hand: Array = lab.game.sides[0].hand.duplicate()
 lab.restart_training(false)
 check(lab.game.sides[0].hand==practice_hand,"treino repete mesma semente")
 lab.game.winner = 0
 lab.save_result()
 check(lab.result_saved and lab.public_duel_result().reward_state=="training" and lab.profile.data==practice_before and FileAccess.get_sha256(lab.profile.path)==practice_hash,"vitoria de treino nao concede progresso ou premios")
 lab.next_campaign_scene()
 check(lab.campaign_index==0 and lab.training_active,"treino nao permite avancar")
 lab.exit_training()
 check(lab.screen_mode=="story" and lab.campaign_index==0 and lab.training_story_step==-1 and not lab.training_active,"treino retorna ao mesmo confronto")
 lab.begin_encounter(0)
 check(lab.screen_mode=="combat" and lab.game.sides.size()==2,"historia entra no duelo")
 lab.game.winner = 1
 var before_loss: Dictionary = lab.profile.data.duplicate(true)
 var before_file: String = FileAccess.get_sha256(lab.profile.path)
 lab.profile.readable = false
 lab.render()
 check(not lab.result_saved and lab.public_duel_result().reward_state=="pending" and lab.result_receipt.is_empty(),"falha de salvamento nao mostra premio confirmado")
 check(is_instance_valid(lab.root.find_child("RetryResultSave",true,false)) and lab.profile.data==before_loss and FileAccess.get_sha256(lab.profile.path)==before_file,"falha preserva perfil e oferece tentativa")
 lab.retry_campaign_scene()
 check(lab.screen_mode=="combat","nao avanca com recompensa pendente")
 lab.profile.readable = true
 lab.render()
 check(lab.result_saved and lab.public_duel_result().reward_state=="confirmed" and lab.result_receipt.xp==0 and lab.result_receipt.gold==0,"salva derrota sem recompensa")
 check(lab.profile.data.campaign_step==0,"derrota nao avanca")
 lab.retry_campaign_scene()
 check(lab.screen_mode=="story" and lab.campaign_index==0,"tenta mesmo duelo")
 var retry_recap: String = lab.story_transition
 lab.open_story_preparation("editor")
 lab.return_from_preparation()
 check(lab.screen_mode=="story" and lab.campaign_index==0 and lab.story_transition==retry_recap,"preserva texto de nova tentativa")
 var near_level: Dictionary = lab.profile.data.duplicate(true)
 near_level.slots[0].xp = Champions.threshold(2)-10
 check(lab.profile.write_profile(near_level),"perfil proximo ao nivel seguinte")
 lab.start_campaign(0)
 check(lab.tower_level==1,"primeira tentativa usa nivel anterior")
 lab.begin_encounter(0)
 lab.game.round_number = 3
 lab.game.sides[0].damage_dealt = 15
 lab.game.winner = 1
 lab.game.events.append({"type":"damage","side":1,"source":0,"amount":15,"blocked":12,"hp_after":40})
 lab.event_cursor = lab.game.events.size()
 lab.render()
 check(lab.result_saved and lab.result_receipt.xp==10 and lab.result_receipt.level_after==2 and lab.profile.data.campaign_step==0,"derrota elegivel concede XP sem avancar historia")
 check(is_instance_valid(lab.root.find_child("ResultTacticalReview",true,false)),"dica visivel apos derrota com dano bloqueado")
 var review_profile: Dictionary = lab.profile.data.duplicate(true)
 var review_hash: String = FileAccess.get_sha256(lab.profile.path)
 check(lab.root.find_child("ResultReviewDeck",true,false) is Button,"resultado oferece cartas uteis")
 lab.open_review_editor()
 check(lab.screen_mode=="deck_editor" and lab.deck_filter=="tactical" and lab.preparation_review_topics()==["blocked"],"diagnostico abre filtro contextual")
 var reviewed_ids: Array = lab.filtered_cards("tactical","warrior",true)
 var reviewed_legal: bool = true
 for id in reviewed_ids:
  if not Catalog.allowed(id,"warrior") or not lab.profile.data.collection.has(id) or lab.tactical_card_options(id).is_empty():
   reviewed_legal = false
 check(reviewed_legal and not reviewed_ids.is_empty(),"filtro mostra somente cartas possuidas compativeis")
 check(lab.draft_deck==review_profile.slots[0].deck and lab.profile.data==review_profile and FileAccess.get_sha256(lab.profile.path)==review_hash,"diagnostico nao compra nem edita cartas")
 lab.return_from_preparation()
 check(lab.preparation_review_topics().is_empty(),"filtro contextual descartado ao sair")
 var retried: Dictionary = Tower.story_encounter(0,2)
 var retry_hp = lab.root.find_child("StoryEnemyHP",true,false)
 check(lab.screen_mode=="story" and lab.campaign_index==0 and lab.tower_level==2,"nova tentativa recalcula nivel")
 check(retry_hp is Label and retry_hp.text==("Vida inicial: %d HP" % int(Tower.public_preview(retried).hp)),"previsao usa nivel atualizado")
 var evolution_before: Dictionary = lab.profile.data.duplicate(true)
 var evolution_hash: String = FileAccess.get_sha256(lab.profile.path)
 var evolution_recap: String = lab.story_transition
 check(lab.root.find_child("StoryAttributePoints",true,false).text=="1 pontos livres","nivel novo sinaliza ponto disponivel")
 lab.open_story_preparation("attributes")
 check(lab.screen_mode=="attributes" and lab.attribute_slot==0 and not lab.preparation_context.is_empty(),"evolucao abre campeao do confronto")
 lab.confirm_attribute(0,"vitality",identity)
 check(lab.screen_mode=="attribute_confirm" and lab.profile.data==evolution_before and FileAccess.get_sha256(lab.profile.path)==evolution_hash,"simulacao nao grava investimento")
 lab.leave()
 lab.leave()
 check(lab.screen_mode=="story" and lab.campaign_index==0 and lab.story_transition==evolution_recap and lab.profile.data==evolution_before,"cancelar evolucao preserva confronto")
 lab.open_story_preparation("attributes")
 lab.confirm_attribute(0,"vitality",identity)
 lab.apply_attribute(0,"vitality",identity)
 check(lab.screen_mode=="attributes" and lab.profile.data.slots[0].attributes.vitality==1 and Champions.available(lab.profile.data.slots[0])==0,"investimento confirmado na preparacao")
 var evolved_profile: Dictionary = evolution_before.duplicate(true)
 evolved_profile.slots[0].attributes.vitality = 1
 check(lab.profile.data==evolved_profile,"investimento nao altera ouro XP baralho ou progresso")
 lab.leave()
 check(lab.screen_mode=="story" and lab.campaign_index==0 and lab.story_transition==evolution_recap and lab.preparation_context.is_empty(),"evolucao retorna ao mesmo confronto")
 check(lab.root.find_child("StoryChampionHP",true,false).text.contains("75 HP iniciais") and lab.root.find_child("StoryAttributePoints",true,false).text=="0 pontos livres","preparacao atualiza vida e pontos")
 lab.begin_encounter(0)
 check(int(lab.game.sides[0].max_hp)==75 and int(lab.game.sides[0].energy)==DuelEngine.ENERGY_GAIN,"duelo recebe vitalidade e energia inicial correta")
 check(int(lab.game.sides[1].max_hp)==int(Tower.public_preview(retried).hp),"duelo usa mesma vida da previsao atualizada")
 lab.game.winner = 0
 var old_xp: int = int(lab.profile.data.slots[0].xp)
 var old_gold: int = int(lab.profile.data.gold)
 lab.render()
 await process_frame
 await process_frame
 check(lab.profile.data.campaign_step==1,"vitoria salva proxima cena")
 var receipt: Dictionary = lab.result_receipt.duplicate(true)
 var saved_profile: Dictionary = lab.profile.data.duplicate(true)
 check(receipt.xp==int(saved_profile.slots[0].xp)-old_xp and receipt.gold==int(saved_profile.gold)-old_gold and receipt.campaign_after==1,"recibo corresponde ao perfil confirmado")
 check(is_instance_valid(lab.root.find_child("DuelResult",true,false)) and is_instance_valid(lab.root.find_child("ResultXPBar",true,false)) and not is_instance_valid(lab.hand_scroll),"resultado substitui cartas")
 check(lab.root.get_combined_minimum_size().x<=1232,"resultado cabe na largura logica")
 lab.render()
 check(lab.result_receipt==receipt and lab.profile.data==saved_profile,"render nao duplica premio")
 lab.show_duel_history()
 lab.next_campaign_scene()
 check(lab.screen_mode=="combat" and lab.campaign_index==0,"historico bloqueia continuacao")
 lab.close_preview()
 lab.next_campaign_scene()
 check(lab.screen_mode=="story" and lab.campaign_index==1 and lab.tower_route[1]==Campaign.route(1)[1] and Campaign.scene(1).title=="As moedas do vigia","proxima cena automatica")
 lab.show_selection()
 var loaded = Champions.new()
 loaded.path = lab.profile.path
 check(loaded.load_profile() and loaded.data.campaign_step==1,"checkpoint sobrevive ao reload")
 lab.start_campaign(0)
 check(lab.campaign_index==1,"retoma sem repetir duelo anterior")
 check(lab.story_transition==str(Campaign.scene(0).after),"retomar restaura resumo narrativo")
 for i in range(1,Campaign.TOTAL):
  if i==29:
   var boss_before: Dictionary = lab.profile.data.duplicate(true)
   var boss_hash: String = FileAccess.get_sha256(lab.profile.path)
   var boss_enemy: Dictionary = Tower.story_encounter(i,lab.tower_level)
   lab.open_story_preparation("training")
   lab.begin_training()
   check(lab.training_active and lab.campaign_index==i and lab.game.enemy_power==boss_enemy.power and not lab.game.enemy_power_used,"treino de chefe preserva poder real")
   check(int(lab.game.sides[1].max_hp)==int(Tower.public_preview(boss_enemy).hp),"treino de chefe preserva vida ajustada")
   lab.game.winner = 1
   lab.save_result()
   lab.exit_training()
   check(lab.screen_mode=="story" and lab.campaign_index==i and lab.profile.data==boss_before and FileAccess.get_sha256(lab.profile.path)==boss_hash,"derrota de treino de chefe preserva campanha")
   lab.open_story_preparation("editor")
   check(lab.root.find_child("DraftStoryPractice",true,false) is Button and lab.editor_story_step()==i,"editor vinculado oferece treino do chefe")
   var draft_removed: String = str(lab.draft_deck[0])
   var replacement: String = ""
   for card_id in Catalog.DATA:
    if card_id==draft_removed or not Catalog.allowed(card_id,"warrior") or lab.draft_deck.count(card_id)>=mini(int(lab.profile.data.collection.get(card_id,0)),Catalog.copy_limit(card_id)):
     continue
    var candidate: Array = lab.draft_deck.duplicate()
    candidate[0] = card_id
    if Catalog.valid_deck(candidate,"warrior",lab.profile.data.collection):
     replacement = str(card_id)
     break
   check(not replacement.is_empty(),"alternativa legal para rascunho de chefe")
   lab.remove_draft(draft_removed)
   lab.open_training(0,true,true)
   check(lab.screen_mode=="deck_editor" and not lab.training_active,"rascunho incompleto nao inicia treino")
   if not replacement.is_empty():
    lab.add_draft(replacement)
   else:
    lab.add_draft(draft_removed)
   var boss_draft: Array = lab.draft_deck.duplicate()
   lab.open_training(0,true,true)
   check(lab.screen_mode=="training_setup" and lab.training_story_step==i and lab.training_from_draft and lab.training_deck==boss_draft,"treino usa rascunho nao salvo")
   lab.begin_training()
   var trial_cards: Array = lab.game.sides[0].hand+lab.game.sides[0].draw
   trial_cards.sort()
   var draft_sorted: Array = boss_draft.duplicate()
   draft_sorted.sort()
   check(lab.training_active and trial_cards==draft_sorted and lab.game.enemy_power==boss_enemy.power and lab.rival_style==boss_enemy.style,"motor recebe rascunho e chefe real")
   lab.game.winner = 1
   lab.game.events.append({"type":"damage","side":1,"source":0,"amount":5,"blocked":12,"hp_after":40})
   lab.event_cursor = lab.game.events.size()
   lab.render()
   check(lab.root.find_child("ResultReviewDeck",true,false) is Button,"diagnostico disponivel no treino de rascunho")
   lab.open_review_editor()
   check(lab.screen_mode=="deck_editor" and lab.draft_deck==boss_draft and lab.deck_filter=="tactical" and lab.editor_story_step()==i,"diagnostico retorna ao mesmo rascunho")
   check(lab.profile.data==boss_before and FileAccess.get_sha256(lab.profile.path)==boss_hash,"treino e diagnostico preservam o save")
   lab.open_training(0,true,true)
   lab.begin_training()
   lab.game.winner = 0
   lab.save_result()
   lab.exit_training()
   check(lab.screen_mode=="deck_editor" and lab.draft_deck==boss_draft and lab.profile.data==boss_before,"vitoria de treino preserva rascunho sem recompensa")
   lab.return_from_preparation()
   check(lab.screen_mode=="story" and lab.campaign_index==i and lab.profile.data.slots[0].deck==boss_before.slots[0].deck,"descartar apos treino retorna ao confronto sem salvar")
  lab.begin_encounter(0)
  lab.game.winner = 0
  lab.save_result()
  check(lab.profile.data.campaign_step==i+1,"avanco atomico da campanha "+str(i))
  lab.next_campaign_scene()
 check(lab.screen_mode=="ending" and lab.profile.data.tower_cleared==3 and lab.profile.data.unlocked.has("renegade"),"final e desbloqueio")
 check(lab.profile.data.collection.get("action_cleanse",0)==1 and lab.profile.data.collection.get("action_mana",0)==1,"cartas dos novos capitulos")
 check(lab.profile.data.collection.get("combo_breaker",0)==1 and lab.profile.data.collection.get("action_disarm",0)==1,"recompensas VIII e IX")
 check(lab.profile.data.collection.get("last_stand",0)==1,"recompensa final da primeira coroa")
 check(Campaign.EPILOGUE.size()==3,"epilogo narrativo")
 var legacy: Dictionary = lab.profile.data.duplicate(true)
 legacy.version = 6
 legacy.erase("campaign_step")
 var migrated: Variant = lab.profile.migrate_v6(legacy)
 check(migrated!=null and migrated.campaign_step==0 and migrated.gold==legacy.gold and migrated.tower_cleared==3,"historia nova preserva progresso anterior")
 var old_v7: Dictionary = lab.profile.data.duplicate(true)
 old_v7.version = 7
 for old_step in range(41):
  old_v7.campaign_step = old_step
  var upgraded: Variant = lab.profile.migrate_v7(old_v7)
  check(upgraded!=null and upgraded.campaign_step==Campaign.migrate_checkpoint(old_step) and upgraded.gold==old_v7.gold and upgraded.slots==old_v7.slots and upgraded.collection==old_v7.collection,"preserva progresso v7 "+str(old_step))
 var old_v8: Dictionary = lab.profile.data.duplicate(true)
 old_v8.version = 8
 for old_step in range(47):
  old_v8.campaign_step = old_step
  var upgraded_v8: Variant = lab.profile.migrate_v8(old_v8)
  check(upgraded_v8!=null and upgraded_v8.campaign_step==Campaign.V8_NEXT[old_step] and upgraded_v8.gold==old_v8.gold and upgraded_v8.slots==old_v8.slots and upgraded_v8.collection==old_v8.collection,"preserva progresso v8 "+str(old_step))
 old_v8.campaign_step = 47
 check(lab.profile.migrate_v8(old_v8)==null,"rejeita checkpoint v8 invalido")
 var old_v9: Dictionary = lab.profile.data.duplicate(true)
 old_v9.version = 9
 for old_step in range(55):
  old_v9.campaign_step = old_step
  var upgraded_v9: Variant = lab.profile.migrate_v9(old_v9)
  check(upgraded_v9!=null and upgraded_v9.campaign_step==Campaign.V9_NEXT[old_step] and upgraded_v9.gold==old_v9.gold and upgraded_v9.slots==old_v9.slots and upgraded_v9.collection==old_v9.collection,"preserva progresso v9 "+str(old_step))
 var old_v10: Dictionary = lab.profile.data.duplicate(true)
 old_v10.version = 10
 for old_step in range(61):
  old_v10.campaign_step = old_step
  var upgraded_v10: Variant = lab.profile.migrate_v10(old_v10)
  check(upgraded_v10!=null and upgraded_v10.campaign_step==Campaign.V10_NEXT[old_step] and upgraded_v10.gold==old_v10.gold and upgraded_v10.slots==old_v10.slots and upgraded_v10.collection==old_v10.collection,"preserva progresso v10 "+str(old_step))
 var old_v11: Dictionary = lab.profile.data.duplicate(true)
 old_v11.version = 11
 for old_step in range(69):
  old_v11.campaign_step = old_step
  var upgraded_v11: Variant = lab.profile.migrate_v11(old_v11)
  check(upgraded_v11!=null and upgraded_v11.campaign_step==Campaign.V11_NEXT[old_step] and upgraded_v11.gold==old_v11.gold and upgraded_v11.slots==old_v11.slots and upgraded_v11.collection==old_v11.collection,"preserva progresso v11 "+str(old_step))
 var old_v12: Dictionary = lab.profile.data.duplicate(true)
 old_v12.version = 12
 for old_step in range(75):
  old_v12.campaign_step = old_step
  var upgraded_v12: Variant = lab.profile.migrate_v12(old_v12)
  check(upgraded_v12!=null and upgraded_v12.campaign_step==Campaign.V12_NEXT[old_step] and upgraded_v12.gold==old_v12.gold and upgraded_v12.slots==old_v12.slots and upgraded_v12.collection==old_v12.collection,"preserva progresso v12 "+str(old_step))
 var old_v13: Dictionary = lab.profile.data.duplicate(true)
 old_v13.version = 13
 for old_step in range(81):
  old_v13.campaign_step = old_step
  var upgraded_v13: Variant = lab.profile.migrate_v13(old_v13)
  check(upgraded_v13!=null and upgraded_v13.campaign_step==Campaign.V13_NEXT[old_step] and upgraded_v13.gold==old_v13.gold and upgraded_v13.slots==old_v13.slots and upgraded_v13.collection==old_v13.collection,"preserva progresso v13 "+str(old_step))
 var old_v14: Dictionary = lab.profile.data.duplicate(true)
 old_v14.version = 14
 for old_step in range(89):
  old_v14.campaign_step = old_step
  var upgraded_v14: Variant = lab.profile.migrate_v14(old_v14)
  check(upgraded_v14!=null and upgraded_v14.campaign_step==Campaign.V14_NEXT[old_step] and upgraded_v14.gold==old_v14.gold and upgraded_v14.slots==old_v14.slots and upgraded_v14.collection==old_v14.collection,"preserva progresso v14 "+str(old_step))
 old_v14.campaign_step = 89
 check(lab.profile.migrate_v14(old_v14)==null,"rejeita checkpoint v14 invalido")
 old_v13.campaign_step = 81
 check(lab.profile.migrate_v13(old_v13)==null,"rejeita checkpoint v13 invalido")
 old_v12.campaign_step = 75
 check(lab.profile.migrate_v12(old_v12)==null,"rejeita checkpoint v12 invalido")
 old_v11.campaign_step = 69
 check(lab.profile.migrate_v11(old_v11)==null,"rejeita checkpoint v11 invalido")
 old_v10.campaign_step = 61
 check(lab.profile.migrate_v10(old_v10)==null,"rejeita checkpoint v10 invalido")
 old_v9.campaign_step = 55
 check(lab.profile.migrate_v9(old_v9)==null,"rejeita checkpoint v9 invalido")
 old_v7.campaign_step = 41
 check(lab.profile.migrate_v7(old_v7)==null,"rejeita checkpoint antigo invalido")
 lab.show_selection()
 lab.start_campaign(0)
 check(lab.campaign_replay and lab.campaign_index==0,"replay inicia do primeiro duelo")
 lab.open_story_preparation("shop")
 lab.return_from_preparation()
 check(lab.screen_mode=="story" and lab.campaign_replay and lab.campaign_index==0 and not lab.challenge_active,"preparacao conserva replay")
 lab.begin_encounter(0)
 lab.game.winner = 0
 lab.save_result()
 check(lab.profile.data.campaign_step==Campaign.TOTAL,"replay nao apaga conclusao")
 lab.show_selection()
 lab.start_challenge(0)
 check(lab.challenge_active and lab.tower_number==1 and lab.campaign_index==0,"desafio extra automatico")
 var challenge_evolution: Dictionary = lab.profile.data.duplicate(true)
 lab.open_story_preparation("attributes")
 lab.leave()
 check(lab.screen_mode=="story" and lab.challenge_active and lab.challenge_valid and lab.campaign_index==0 and lab.profile.data==challenge_evolution,"evolucao preserva desafio sem recompensas")
 lab.open_story_preparation("editor")
 var challenge_prep: Dictionary = lab.profile.data.duplicate(true)
 lab.open_training(0,true)
 lab.begin_training()
 check(lab.training_active and not lab.challenge_active,"treino separado do desafio")
 lab.exit_training()
 check(lab.screen_mode=="deck_editor" and not lab.preparation_context.is_empty(),"treino retorna ao rascunho de preparacao")
 lab.return_from_preparation()
 check(lab.screen_mode=="story" and lab.challenge_active and lab.challenge_valid and lab.tower_number==1 and lab.campaign_index==0 and not lab.campaign_replay,"preparacao restaura desafio apos treino")
 check(lab.profile.data==challenge_prep,"treino e preparacao nao concedem premios")
 lab.open_story_preparation("editor")
 lab.open_training(0,true,true)
 lab.begin_training()
 check(lab.training_active and lab.training_story_step==0 and not lab.challenge_active,"treino de rascunho nao executa desafio oficial")
 lab.exit_training()
 check(lab.screen_mode=="deck_editor" and lab.editor_story_step()==0,"ensaio do desafio retorna ao editor")
 lab.return_from_preparation()
 check(lab.screen_mode=="story" and lab.challenge_active and lab.challenge_valid and lab.profile.data==challenge_prep,"ensaio preserva meta e premios do desafio")
 var save_path: String = lab.profile.path
 lab.queue_free()
 await process_frame
 DirAccess.remove_absolute(save_path)
 if FileAccess.file_exists(save_path+".tmp"):
  DirAccess.remove_absolute(save_path+".tmp")

func test_tactical_expansion() -> void:
 var game = fixture()
 game.sides[0].hand = ["action_cleanse","strike"]
 game.sides[0].statuses = {"burn":{"damage":3,"remaining":1,"source":1},"poison":{"damage":4,"remaining":2,"source":1}}
 check(game.play(0,0) and game.sides[0].statuses.has("burn") and not game.sides[0].statuses.has("poison"),"purificacao remove maior dano futuro")
 check(game.sides[0].energy==2 and not game.sides[0].attacked and game.play(0,0),"purificacao nao consome ataque")
 game = fixture()
 game.sides[0].hand = ["action_cleanse"]
 check(not game.play(0,0) and game.sides[0].energy==3,"purificacao vazia nao gasta energia")
 game = fixture()
 game.sides[0].hand = ["hunter_antidote"]
 game.sides[0].statuses = {"burn":{"damage":3,"remaining":1,"source":1},"poison":{"damage":4,"remaining":2,"source":1}}
 check(game.play(0,0) and game.sides[0].statuses.is_empty(),"antidoto remove dois efeitos")
 game = fixture()
 game.sides[0].hand = ["action_mana","heavy"]
 game.sides[0].energy = 1
 check(game.play(0,0) and game.sides[0].energy==2 and game.play(0,0),"recarga permite ataque no mesmo turno")
 game = fixture()
 game.sides[0].hand = ["action_mana"]
 game.sides[0].energy = 9
 check(game.play(0,0) and game.sides[0].energy==9,"recarga limitada pela capacidade")
 game = fixture()
 game.sides[0].hand = ["samurai_tri_cut","strike","heavy"]
 game.sides[0].energy = 5
 check(game.play(0,0,2) and game.sides[1].hp==49 and game.sides[0].hand==["strike"] and game.sides[0].energy==1,"tres cortes usa duas cartas")
 game = fixture()
 game.sides[0].hand = ["renegade_reap"]
 game.sides[0].hp = 40
 game.sides[0].energy = 4
 check(game.play(0,0) and game.sides[0].hp==48 and game.sides[1].hp==56 and game.sides[1].statuses.has("bleed"),"ceifa cura e aplica sangramento")
 game = fixture()
 game.sides[0].hand = ["action_cleanse"]
 game.sides[0].statuses = {"poison":{"damage":5,"remaining":2,"source":1}}
 check(AI.choose(game.view_for(0))==0,"IA usa purificacao util")
 game.sides[0].statuses.clear()
 check(AI.choose(game.view_for(0))==-1,"IA nao gasta purificacao vazia")
 check(not Catalog.allowed("mage_emberstorm","warrior") and Catalog.allowed("mage_emberstorm","mage"),"especializacao preservada")

func test_boss_powers() -> void:
 var bosses: int = 0
 var minis: int = 0
 for step in range(Campaign.TOTAL):
  if Campaign.rank(step)=="CHEFE":
   bosses += 1
  elif Campaign.rank(step)=="MINICHEFE":
   minis += 1
  var spec: Dictionary = Campaign.power(step)
  if not spec.is_empty():
   check(not Campaign.power_description(spec).is_empty(),"poder anunciado")
 check(bosses==10 and minis==20,"dez chefes e vinte minichefes")
 var game = fixture()
 game.enemy_power = Campaign.power(Campaign.LEGACY_INDEX.find(3))
 game.sides[1].hp = 37
 game.end_turn(0)
 check(not game.enemy_power_used and game.sides[1].focus==0,"acima de metade nao ativa")
 game.end_turn(1)
 game.sides[1].hp = 36
 game.end_turn(0)
 check(game.enemy_power_used and game.sides[1].focus==5 and not game.sides[1].attacked,"foco ativa no turno do chefe")
 game.sides[1].hand = ["strike","strike"]
 check(game.play(1,0) and game.sides[0].hp==60 and not game.play(1,0),"poder nao concede ataque extra")
 game.end_turn(1)
 game.end_turn(0)
 check(game.sides[1].focus==0,"poder nao se repete")
 game = fixture()
 game.enemy_power = Campaign.power(Campaign.LEGACY_INDEX.find(7))
 game.sides[1].hp = 36
 game.sides[1].energy = 8
 game.end_turn(0)
 check(game.enemy_power_used and game.sides[1].energy==9,"recarga respeita capacidade")
 game = fixture()
 game.enemy_power = Campaign.power(Campaign.LEGACY_INDEX.find(11))
 game.sides[1].hp = 36
 game.end_turn(0)
 check(game.enemy_power_used and game.sides[1].hp==46,"cura do chefe")
 game = fixture()
 game.enemy_power = Campaign.power(Campaign.LEGACY_INDEX.find(19))
 game.sides[1].hp = 36
 game.end_turn(0)
 check(not game.enemy_power_used,"purificacao espera efeito")
 game.end_turn(1)
 game.sides[1].statuses = {"poison":{"damage":4,"remaining":2,"source":0}}
 game.end_turn(0)
 check(game.enemy_power_used and game.sides[1].statuses.is_empty() and game.sides[1].hp==32,"purificacao apos pulso de dano")
 game = fixture()
 game.enemy_power = Campaign.power(Campaign.LEGACY_INDEX.find(11))
 game.sides[1].hp = 1
 game.sides[1].statuses = {"poison":{"damage":4,"remaining":2,"source":0}}
 game.end_turn(0)
 check(game.winner==0 and not game.enemy_power_used,"poder nao ressuscita derrotado")

func test_defensive_expansion() -> void:
 var game = fixture()
 game.sides[0].hand = ["double_cut","heavy"]
 game.sides[0].energy = 4
 game.sides[1].field = [{"id":"combo_breaker","remaining":2},{"id":"guard","remaining":1}]
 check(game.play(0,0,1) and game.sides[1].hp==67,"reducao e bloqueio na fusao")
 check(game.sides[1].field.is_empty(),"reacoes consumidas uma vez")
 game = fixture()
 game.sides[0].hand = ["warrior_breaker"]
 game.sides[0].energy = 4
 game.sides[1].field = [{"id":"warrior_deflect","remaining":2},{"id":"guard","remaining":1}]
 check(game.play(0,0) and game.sides[1].hp==65,"penetracao remove escudo mas nao reducao")
 game = fixture()
 game.sides[0].hand = ["venom_dart"]
 game.sides[1].field = [{"id":"soften_blow","remaining":1},{"id":"guard","remaining":1}]
 check(game.play(0,0) and game.sides[1].hp==72 and game.sides[1].statuses.is_empty(),"ataque sem dano nao aplica veneno")
 game = fixture()
 game.sides[0].hand = ["hunter_discover","heavy"]
 game.sides[1].field = [{"id":"dodge","remaining":1},{"id":"light_trap","remaining":2}]
 check(game.play(0,0) and game.sides[0].energy==2 and game.sides[1].field.size()==1,"desarme custa energia e remove a mais antiga")
 check(game.sides[1].discard.has("dodge") and game.sides[1].field[0].id=="light_trap","descarta sem ativar")
 check(game.play(0,0) and game.sides[1].hp==59,"desarme nao consome ataque")
 game = fixture()
 game.sides[0].hand = ["mage_unbind"]
 game.sides[1].field = [{"id":"guard","remaining":1}]
 check(game.play(0,0) and game.sides[1].field.is_empty(),"dissolver remove ate duas reacoes")
 game = fixture()
 game.sides[0].hand = ["action_disarm"]
 check(not game.play(0,0) and game.sides[0].energy==3,"desarme vazio nao consome energia")
 check(AI.choose(game.view_for(0))==-1,"IA nao desperdiça desarme")
 game.sides[1].field = [{"id":"guard","remaining":1}]
 var public_view: Dictionary = game.view_for(0)
 check(AI.choose(public_view)==0 and not public_view.opponent.has("field"),"IA desarma sem consultar identidade da armadilha")
 check(not Catalog.allowed("mage_unbind","hunter") and Catalog.allowed("mage_unbind","mage"),"controle exclusivo")

# Regressao: duas especialidades ofensivas novas nao devem substituir uma a outra.
func test_specialty_preservation() -> void:
 var encounter: Dictionary = Tower.encounter(3,"demon",1,5)
 var protected_ids: Array = ["warrior_iron_march","warrior_iron_finish"]
 Tower.replace_specialty(encounter,"warrior_iron_march",protected_ids)
 Tower.replace_specialty(encounter,"warrior_iron_finish",protected_ids)
 check(encounter.deck.has("warrior_iron_march") and encounter.deck.has("warrior_iron_finish"),"duas especialidades ofensivas preservadas")
 var available: Dictionary = {}
 for id in Catalog.DATA:
  available[id] = Catalog.copy_limit(id)
 check(Catalog.valid_deck(encounter.deck,"warrior",available),"especialidades preservam baralho legal")

# Todas as cartas devem poder entrar no motor em condicoes legais.
# Inclui efeitos condicionais e a conservacao das cartas durante a resolucao.
func test_full_catalog_legality() -> void:
 for id in Catalog.DATA:
  var game = fixture()
  var card: Dictionary = Catalog.DATA[id]
  game.sides[0].hand = [id]
  if Catalog.is_fusion_activator(id):
   check(not game.play(0,0),"iniciador não pode ser usado sozinho")
   game.sides[0].hand = [id,card.fusion_materials[0],card.fusion_materials[1]]
   game.sides[0].energy = 9
   var expected_card: Dictionary = Catalog.fuse_cards(str(card.fusion_materials[0]),str(card.fusion_materials[1]))
   var expected_draw: int = 0
   for effect in Catalog.effect_list(expected_card):
    if expected_card.type=="action" and effect.effect=="draw":
     expected_draw += mini(int(effect.value),game.sides[0].draw.size())
   check(game.play(0,1,2,0) and game.sides[0].hand.size()==expected_draw,"iniciador ativa dois materiais")
   continue
  var partner: int = -1
  if card.type=="combo":
   game.sides[0].hand.append(card.combo_parts[0])
   partner = 1
  game.sides[0].energy = int(game.sides[0].cap)
  game.sides[0].hp = 40
  game.sides[0].statuses = {"burn":{"damage":1,"remaining":2,"source":1}}
  game.sides[1].hp = 24
  game.sides[1].statuses = {"poison":{"damage":1,"remaining":2,"source":0}}
  if card.type=="action" and card.effect=="dispel":
   game.sides[1].field = [{"id":"guard","remaining":2}]
  var owned_before: int = game.sides[0].hand.size()+game.sides[0].draw.size()+game.sides[0].discard.size()+game.sides[0].field.size()
  check(game.invalid_reason(0,0).is_empty(),"carta legal "+id)
  check(game.play(0,0,partner),"carta executavel "+id)
  var own: Dictionary = game.sides[0]
  var enemy: Dictionary = game.sides[1]
  check(own.hand.size()+own.draw.size()+own.discard.size()+own.field.size()==owned_before,"conservacao das cartas "+id)
  check(own.energy>=0 and own.energy<=own.cap and own.hp>=0 and own.hp<=own.max_hp and enemy.hp>=0 and enemy.hp<=enemy.max_hp,"limites apos carta "+id)

# Classificacao visual deve cobrir todo ataque, inclusive cartas antigas.
func test_combat_visual_routes() -> void:
 var lab = load("res://duel_lab.tscn").instantiate()
 for id in Catalog.DATA:
  var card: Dictionary = Catalog.DATA[id]
  if not Catalog.is_offensive(card):
   continue
  var event: Dictionary = {"id":id,"school":card.school,"hit_count":card.hits.size()}
  var kind: String = lab.strike_kind(event)
  check(kind in ["magic","arrow","heavy","combo","melee"],"rota visual "+id)
  if card.school=="magic":
   check(kind=="magic","magia usa projetil "+id)
  elif id.begins_with("hunter_") or id=="venom_dart":
   check(kind=="arrow","flecha usa projetil "+id)
 check(lab.strike_kind({"school":"counter"})=="counter","contra-ataque distinto")
 check(lab.strike_kind({"id":"warrior_iron_finish","school":"physical"})=="heavy","golpe pesado distinto")
 check(lab.projectile_tint({"id":"hunter_venom_ambush","school":"physical"})==Color("9cdb79"),"projetil de veneno")
 lab.free()

func test_explicit_combos() -> void:
 var count: int = 0
 for id in Catalog.DATA:
  var card: Dictionary = Catalog.DATA[id]
  if card.type!="combo":
   continue
  count += 1
  check(card.hits.size()==1 and not card.combo_parts.is_empty(),"receita de duas cartas "+id)
  for part in card.combo_parts:
   var result: Dictionary = Catalog.fuse_cards(id,part)
   check(Catalog.DATA[part].type=="attack" and id in Catalog.DATA[part].combo_part_of and result.hits.size()==1,"material valido "+str(part))
   check(int(result.cost)==int(card.cost)+int(Catalog.DATA[part].cost),"custo total "+id)
 check(count==16,"dezesseis receitas")
 var game = fixture()
 game.sides[0].hand = ["arcane_combo","burning_bolt","guard"]
 game.sides[0].energy = 5
 var before: Dictionary = game.sides[0].duplicate(true)
 check(not game.play(0,0) and not game.play(0,0,0) and not game.play(0,0,2) and game.sides[0]==before,"tentativa invalida nao consome nada")
 check(game.play(0,0,1) and game.sides[1].hp==49 and game.sides[1].statuses.has("burn") and game.sides[0].energy==0 and game.sides[0].hand==["guard"],"fusao preserva queimadura")
 check(game.sides[0].attack_history.total==1 and game.sides[0].attack_history.combo==1,"um unico ataque")
 game = fixture()
 game.sides[0].hand = ["heavy","double_cut"]
 game.sides[0].energy = 4
 game.sides[1].field = [{"id":"dodge","remaining":1}]
 check(game.play(0,1,0) and game.sides[1].hp==72 and game.sides[0].hand.is_empty() and game.sides[0].energy==0,"esquiva cancela fusao inteira")
 game = fixture()
 game.sides[0].hand = ["double_cut","heavy"]
 game.sides[0].energy = 2
 check(not game.play(0,0,1) and game.sides[0].hand.size()==2 and game.sides[0].energy==2,"sem energia nao consome cartas")
 game.sides[0].energy = 4
 game.sides[1].hp = 20
 check(AI.choose(game.view_for(0))==0 and AI.choose_partner(game.view_for(0),0)==1,"IA escolhe fusao letal")
 check(not game.view_for(1).opponent.has("hand"),"IA sem mao inimiga")
 var toxic: Dictionary = Catalog.fuse_cards("toxic_combo","bleeding_cut")
 check(Catalog.attack_statuses(toxic).size()==2,"dois efeitos negativos distintos")

func test_extra_fusions() -> void:
 check(Catalog.EXTRA_FUSIONS.size()==12,"doze receitas adicionais")
 for key in Catalog.EXTRA_FUSIONS:
  var parts: PackedStringArray = str(key).split("+")
  var card: Dictionary = Catalog.fuse_cards(parts[0],parts[1])
  check(not card.is_empty() and card==Catalog.fuse_cards(parts[1],parts[0]) or (not card.is_empty() and card.name==Catalog.fuse_cards(parts[1],parts[0]).name),"receita simetrica "+key)
  var duel = fixture()
  duel.sides[0].hand = [parts[0],parts[1]]
  duel.sides[0].energy = 9
  var untouched: Dictionary = duel.sides[0].duplicate(true)
  check(not duel.play(0,0,1) and duel.sides[0]==untouched,"receita exige carta iniciadora própria "+key)
  var activation: String = Catalog.fusion_activator_id(parts[0],parts[1])
  duel.sides[0].hand.append(activation)
  duel.sides[0].hp = 40
  var draw_before: int = duel.sides[0].draw.size()
  var expected_draw: int = 0
  for item in Catalog.effect_list(card):
   if card.type=="action" and item.effect=="draw":
    expected_draw += mini(int(item.value),draw_before)
  check(duel.fusion_reason(0,0,1).is_empty() and duel.play(0,0,1),"receita executavel "+key)
  check(duel.sides[0].hand.size()==expected_draw and duel.sides[0].draw.size()==draw_before-expected_draw,"consumo e compra corretos "+key)
  if card.type=="reaction":
   check(duel.sides[0].field.size()==1 and duel.sides[0].discard==[activation],"armadilha ocupa um espaco e consome iniciador "+key)
  else:
   check(duel.sides[0].discard.size()==3 and activation in duel.sides[0].discard,"iniciador e dois materiais descartados "+key)
 var game = fixture()
 game.sides[0].hand = ["guard","riposte","fusion_vengeful_defense"]
 game.sides[0].energy = 3
 check(game.play(0,0,1) and game.sides[0].energy==0,"prepara defesa vingativa")
 check(game.events[-1].type=="prepared" and not game.events[-1].has("material") and not game.view_for(1).opponent.has("field"),"fusao de armadilha permanece oculta")
 game.end_turn(0)
 game.sides[1].hand = ["heavy"]
 check(game.play(1,0) and game.sides[0].hp==67 and game.sides[1].hp==63,"bloqueia oito e contra-ataca nove")
 check(game.sides[0].field.is_empty() and game.sides[0].discard.has("guard") and game.sides[0].discard.has("riposte"),"dois materiais no descarte apos ativar")
 game = fixture()
 game.sides[0].hand = ["guard","riposte","fusion_vengeful_defense"]
 game.sides[0].energy = 3
 check(game.play(0,0,1),"armadilha para expirar")
 game.end_turn(0)
 game.end_turn(1)
 check(game.sides[0].field.is_empty() and game.sides[0].discard.size()==3,"expiracao conserva materiais e iniciador")
 game = fixture()
 game.sides[0].hand = ["guard","riposte","fusion_vengeful_defense"]
 game.sides[0].energy = 3
 check(game.play(0,0,1),"armadilha para desarmar")
 game.end_turn(0)
 game.sides[1].hand = ["action_disarm"]
 check(game.play(1,0) and game.sides[0].discard.size()==3 and game.sides[0].field.is_empty(),"desarme conserva materiais e iniciador")
 game = fixture()
 game.sides[0].hand = ["flame_enchantment","heavy","fusion_flaming_sword"]
 game.sides[0].energy = 3
 check(game.play(0,0,1) and game.sides[1].hp==54 and game.sides[1].statuses.has("burn") and game.sides[0].attacked,"espada flamejante")
 game = fixture()
 game.sides[0].hand = ["action_heal","action_mana","fusion_reinvigoration"]
 game.sides[0].hp = 40
 check(game.play(0,0,1) and game.sides[0].hp==45 and game.sides[0].energy==3 and game.sides[0].action_used and not game.sides[0].attacked,"suporte cura e recarrega")
 game = fixture()
 game.sides[0].hand = ["guard","riposte","fusion_vengeful_defense"]
 game.sides[0].field = [{"id":"guard","remaining":1},{"id":"guard","remaining":1},{"id":"guard","remaining":1}]
 check(not game.play(0,0,1) and game.sides[0].hand.size()==3,"limite de armadilhas protege fusao")

func test_deck_fusion_recipes() -> void:
 check(Catalog.deck_fusions(["guard","riposte"]).is_empty(),"receita comum sem iniciador não disponível")
 check(Catalog.deck_fusions(["guard","riposte",Catalog.FUSION_SEAL]).is_empty(),"iniciador de investida não ativa defesa")
 var charge = fixture()
 charge.sides[0].hand = [Catalog.FUSION_SEAL,"strike","heavy","fusion_vengeful_defense"]
 charge.sides[0].energy = 3
 var untouched: Dictionary = charge.sides[0].duplicate(true)
 check(not charge.play(0,1,2,3) and charge.sides[0]==untouched,"iniciador errado não consome recursos")
 check(charge.play(0,1,2,0) and charge.sides[1].hp==50 and charge.sides[0].discard.size()==3 and charge.sides[0].hand==["fusion_vengeful_defense"],"Investida cortante executa e descarta exatamente três cartas")
 var pairs: Array = Catalog.deck_fusions(["heavy","double_cut","heavy","strike","guard","riposte",Catalog.FUSION_SEAL,"fusion_vengeful_defense"])
 check(pairs.size()==4,"receitas distintas sem duplicar copias")
 var names: Array = []
 for pair in pairs:
  names.append(pair.card.name)
  check(Catalog.can_fuse(pair.first,pair.second),"orientacao da receita")
 check(names.has("Corte combinado + Investida") and names.has("Defesa vingativa") and names.has("Investida cortante"),"receitas encontradas")
 check(Catalog.deck_fusions(["guard","guard"]).is_empty(),"copias sem receita nao fundem")
 for hero in Catalog.DECKS:
  check(not Catalog.deck_fusions(Catalog.DECKS[hero]).is_empty(),"baralho inicial tem fusoes "+hero)

func test_fusion_visuals() -> void:
 var fx = preload("res://scripts/duel/fusion_fx.gd")
 var lab = load("res://duel_lab.tscn").instantiate()
 var pairs: Array = Catalog.deck_fusions(Catalog.DATA.keys())
 check(pairs.size()==81,"todas as 81 fusoes tem apresentacao")
 for pair in pairs:
  var visual: Dictionary = fx.profile(pair.first,pair.second)
  check(not visual.is_empty() and visual.kind in ["magic","arrow","heavy","combo","support","trap"],"perfil visual "+pair.card.name)
  var expected: String = "support" if pair.card.type=="action" else ("trap" if pair.card.type=="reaction" else "attack")
  check((visual.kind==expected) if expected!="attack" else (visual.kind in ["magic","arrow","heavy","combo"]),"categoria visual "+pair.card.name)
  if pair.card.type=="combo":
   var event: Dictionary = {"id":pair.first,"material":pair.second,"school":pair.card.school}
   check(lab.hit_vfx(event)==visual.impact and lab.strike_kind(event)==visual.kind,"impacto usa resultado "+pair.card.name)
  else:
   check(visual.shape==("plus" if pair.card.type=="action" else "shield"),"simbolo de suporte ou armadilha "+pair.card.name)
 for pair in [["flame_enchantment","heavy"],["guard","riposte"],["action_heal","action_mana"]]:
  var stage: Node2D = fx.make_stage(pair[0],pair[1],null,null,0)
  check(stage.has_node("BaseCard") and stage.has_node("MaterialCard") and stage.has_node("ResultGlyph"),"cena visual tem dois materiais e resultado")
  check(stage.get_node("Result").text==Catalog.fuse_cards(pair[0],pair[1]).name,"revela nome correto")
  check(is_zero_approx(stage.get_node("ResultGlyph").modulate.a),"resultado inicialmente oculto")
  stage.free()
 check(lab.hit_vfx({"id":"flame_enchantment","material":"heavy","school":"physical"})=="fire","espada flamejante tem impacto de fogo")
 check(lab.hit_vfx({"id":"arcane_combo","material":"burning_bolt","school":"magic"})=="fire","material magico define impacto")
 check(lab.hit_vfx({"id":"toxic_combo","material":"venom_dart","school":"physical"})=="poison","fusao venenosa tem impacto proprio")
 check(lab.hit_vfx({"id":"strike","school":"physical"})=="slash","ataque comum permanece")
 var game = fixture()
 game.sides[0].hand = ["flame_enchantment","heavy","fusion_flaming_sword"]
 game.sides[0].energy = 3
 check(game.play(0,0,1),"fusao para validar eventos")
 var impacts: Array = []
 for event in game.events:
  if event.type=="damage":
   impacts.append(event)
 check(impacts.size()==1 and impacts[0].material=="heavy" and impacts[0].id=="flame_enchantment","um impacto publica os dois materiais")
 game = fixture()
 game.sides[0].hand = ["guard","riposte","fusion_vengeful_defense"]
 game.sides[0].energy = 3
 check(game.play(0,0,1),"preparo oculto para validar revelacao")
 check(not game.events[-1].has("material") and not game.events[-1].has("id"),"preparo nao dispara animacao de fusao")
 game.end_turn(0)
 game.sides[1].hand = ["heavy"]
 game.play(1,0)
 var reveals: int = 0
 for event in game.events:
  if event.type=="reaction" and event.get("first",false) and event.get("material","")=="riposte":
   reveals += 1
 check(reveals==1,"armadilha fundida revelada uma vez")
 lab.free()

func test_card_faces() -> void:
 var visual = preload("res://scripts/duel/card_visual.gd")
 var lab = load("res://duel_lab.tscn").instantiate()
 var keys: Dictionary = {}
 for id in Catalog.DATA:
  var card: Dictionary = Catalog.DATA[id]
  var path: String = visual.symbol_path(id,card)
  check(ResourceLoader.exists(path),"simbolo valido "+id)
  check(ResourceLoader.exists(lab.card_icon_path(id)) and not lab.card_icon_path(id).ends_with(".svg"),"arte original PNG carregavel "+id)
  check(ResourceLoader.exists(visual.frame_path(card)),"moldura original "+id)
  check(not visual.primary(card).is_empty() and not visual.secondary(card).is_empty(),"indicadores "+id)
  keys[visual.symbol_key(id,card)] = true
 check(keys.size()>=20,"familias de simbolos distintas")
 var category_colors: Array = []
 for id in ["strike","double_cut","action_heal","guard"]:
  category_colors.append(visual.color(Catalog.DATA[id]))
 check(category_colors[0]!=category_colors[1] and category_colors[1]!=category_colors[2] and category_colors[2]!=category_colors[3] and category_colors[0]!=category_colors[3],"cores por categoria")
 check(visual.primary(Catalog.DATA.double_cut)=="BASE 10 DANO" and visual.secondary(Catalog.DATA.double_cut)=="REQUER MATERIAL","combo nao promete dano final")
 check(visual.primary(Catalog.DATA.guard)=="BLOQUEIO 8" and visual.secondary(Catalog.DATA.guard)=="ATAQUE | 1 T","armadilha informa gatilho e prazo")
 check(visual.primary(Catalog.DATA.action_heal)=="CURA 5 HP","acao mostra efeito")
 check(visual.symbol_key("flame_enchantment",Catalog.DATA.flame_enchantment)=="fire","encantamento identificado")
 var host = Button.new()
 host.size = Vector2(140,176)
 var face: Control = visual.make_face(host,"guard",Catalog.DATA.guard,null,0,true,false)
 check(face.get_node("Footer").text=="FUSAO DISPONIVEL" and face.get_node("Type").text=="ARMADILHA","fusao opcional visivel")
 check(face.get_node("Art") is TextureRect and face.get_node("Rarity").text=="COM","arte e raridade separadas")
 check(face.get_node("OriginalFrame").texture!=null and face.get_node("EnergyRibbon").texture!=null,"moldura e faixa de energia do pacote")
 check(visual.display_cost(Catalog.DATA.fusion_seal)==3 and visual.frame_path(Catalog.DATA.fusion_seal).ends_with("gold.png"),"iniciador mostra custo total na moldura de fusao")
 check(visual.primary(Catalog.DATA.fusion_seal)=="DANO 22","carta iniciadora mostra o efeito real")
 host.free()
 lab.free()

func test_arena_pose() -> void:
 var lab = load("res://duel_lab.tscn").instantiate()
 for viewport in [Vector2(1232,218),Vector2(600,180),Vector2(1600,300)]:
  var left: Dictionary = lab.arena_pose(viewport,0)
  var right: Dictionary = lab.arena_pose(viewport,1)
  check(is_equal_approx(left.position.x+right.position.x,viewport.x),"arena simetrica")
  check(left.position.y==viewport.y-20 and right.position.y==left.position.y,"piso consistente")
  check(left.ratio>0.0 and left.ratio<=1.18 and is_equal_approx(left.ratio,right.ratio),"escala proporcional limitada")
 lab.free()

func test_combat_motion() -> void:
 var motion = preload("res://scripts/duel/combat_motion.gd")
 var lab = load("res://duel_lab.tscn").instantiate()
 for viewport in [Vector2(1232,218),Vector2(600,180),Vector2(1600,300)]:
  for side in range(2):
   var home: Vector2 = lab.arena_pose(viewport,side).position
   var target: Vector2 = lab.arena_pose(viewport,1-side).position
   for kind in ["melee","heavy","combo","counter"]:
    for fused in [false,true]:
     var plan: Dictionary = motion.contact_plan(home,target,viewport.x,kind,fused)
     var direction: float = signf(target.x-home.x)
     check(plan.home==home and plan.contact.y==home.y,"deslocamento permanece no piso "+kind)
     check(is_equal_approx(absf(target.x-plan.contact.x),float(plan.reach)),"distancia real do golpe "+kind)
     check((plan.contact.x-home.x)*direction>=0.0 and (target.x-plan.contact.x)*direction>=0.0,"nao atravessa adversario "+kind)
     check(absf(target.x-plan.contact.x)<absf(target.x-home.x)*0.5,"aproxima mais da metade da distancia "+kind)
     check(plan.anticipation.x>=0.0 and plan.anticipation.x<=viewport.x,"antecipacao dentro da arena "+kind)
     check(plan.approach_time>=0.12 and plan.approach_time<=0.43 and plan.return_time>=0.13 and plan.return_time<=0.34,"tempos limitados "+kind)
 check(motion.is_ranged("magic") and motion.is_ranged("arrow") and not motion.is_ranged("combo"),"projeteis nao deslocam personagem")
 check(motion.animation("melee",false)=="attack" and motion.animation("heavy",true)=="special" and motion.animation("magic",false)=="special","animacao correta")
 for count in [1,4,8,12]:
  for fps in [9.0,13.0,24.0]:
   check(motion.impact_delay(count,fps,false)>=0.075 and motion.impact_delay(count,fps,false)<=0.22,"momento do impacto limitado")
 lab.free()

func test_bundled_actors() -> void:
 var actor_script = preload("res://scripts/actor.gd")
 var lab = load("res://duel_lab.tscn").instantiate()
 var sizes: Dictionary = {"idle":4,"attack":6,"special":6,"hurt":3,"death":6}
 check(actor_script.FALLBACK_PROFILES.size()==6,"seis modelos incluidos")
 for id in actor_script.FALLBACK_PROFILES:
  check(actor_script.source_kind(id) in ["vector","original"],"modelo disponivel "+id)
  check(lab.available_actor(id)==id,"nao troca identidade "+id)
  for anim in sizes:
   var path: String = actor_script.sheet_path(id,anim,"vector")
   var sheet: Texture2D = load(path) as Texture2D
   check(sheet!=null and sheet.get_height()==96 and sheet.get_width()==int(sizes[anim])*96,"folha vetorial valida "+id+" "+anim)
  var sprite = actor_script.new()
  sprite.configure(id,true)
  check(sprite.flip_h and sprite.sprite_frames!=null,"ator orientado "+id)
  for anim in sizes:
   check(sprite.sprite_frames.has_animation(anim) and sprite.sprite_frames.get_frame_count(anim)>0,"animacao presente "+id+" "+anim)
   check(sprite.sprite_frames.get_animation_loop(anim)==(anim=="idle"),"loop correto "+id+" "+anim)
   if actor_script.source_kind(id)=="vector":
    check(sprite.sprite_frames.get_frame_count(anim)==int(sizes[anim]),"quadros proprios "+id+" "+anim)
    check(is_equal_approx(sprite.sprite_frames.get_animation_speed(anim),float(actor_script.FALLBACK_PROFILES[id][anim])),"ritmo proprio "+id+" "+anim)
  if actor_script.source_kind(id)=="vector":
   check(sprite.offset==Vector2(0,-36),"ancora de pe "+id)
  sprite.act("death")
  sprite.act("idle")
  check(sprite.dying and sprite.animation=="death","morte nao volta ao repouso "+id)
  sprite.free()
 for step in range(Campaign.TOTAL):
  var encounter: Dictionary = Campaign.scene(step)
  if encounter.has("actor"):
   var id: String = str(encounter.actor)
   check(lab.available_actor(id)==id,"identidade do confronto "+str(step))
 lab.free()

func test_boss_visuals() -> void:
 var visual = preload("res://scripts/duel/boss_visual.gd")
 var special: int = 0
 var bosses: int = 0
 var crests: Dictionary = {}
 for step in range(Campaign.TOTAL):
  var spec: Dictionary = visual.profile(step)
  if Campaign.rank(step)=="CONFRONTO":
   check(spec.is_empty(),"confronto comum sem selo "+str(step))
   continue
  special += 1
  if spec.rank=="CHEFE":
   bosses += 1
  check(spec.rank==Campaign.rank(step) and spec.chapter==Campaign.chapter(step),"identidade especial "+str(step))
  check(spec.power==Campaign.power(step),"poder original preservado "+str(step))
  check(ResourceLoader.exists(spec.crest),"emblema disponivel "+str(step))
  check(load(spec.crest) is Texture2D,"textura do emblema "+str(step))
  crests[spec.crest] = true
  check(spec.radius==(48.0 if spec.rank=="CHEFE" else 35.0),"hierarquia do selo "+str(step))
  check(visual.power_text(spec.power,false)=="PODER: DISPONIVEL" and visual.power_text(spec.power,true)=="PODER: USADO","estado do poder "+str(step))
  check(visual.power_hint(spec.power,false).contains(str(spec.power.name)),"descricao do poder "+str(step))
  var actor = AnimatedSprite2D.new()
  actor.scale = Vector2(2,2)
  var seal: Node2D = visual.decorate(actor,step)
  check(seal!=null and seal.has_node("PowerMarks") and seal.scale==Vector2(0.5,0.5),"selo proporcional "+str(step))
  visual.set_consumed(seal,true)
  check(seal.get_node("PowerMarks").modulate.a<0.5,"marcas desativadas "+str(step))
  actor.free()
 check(special==30 and bosses==10 and crests.size()==10,"dez chefes, vinte minichefes, dez emblemas")
 check(visual.profile(-1).is_empty() and visual.profile(Campaign.TOTAL).is_empty(),"limites do catalogo visual")

func test_duel_audio() -> void:
 var audio = preload("res://scripts/duel/duel_audio.gd")
 var signatures: Dictionary = {}
 for id in audio.CUES:
  var stream: AudioStreamWAV = audio.cue(id)
  var data: PackedByteArray = stream.data
  var count: int = data.size()/2
  var peak: int = 0
  for i in range(count):
   peak = maxi(peak,absi(data.decode_s16(i*2)))
  check(stream.mix_rate==22050 and not stream.stereo and stream.format==AudioStreamWAV.FORMAT_16_BITS,"formato PCM "+id)
  check(count==roundi(float(audio.CUES[id][0])*22050) and peak>100 and peak<=24576,"duracao e pico "+id)
  check(data.decode_s16(0)==0 and data.decode_s16(data.size()-2)==0,"bordas sem salto "+id)
  signatures[data.hex_encode().sha256_text()] = true
 check(signatures.size()==audio.CUES.size(),"sons distintos")
 check(audio.cue("__missing__")==null,"som desconhecido sem erro")
 for id in audio.AMBIENCES:
  var stream: AudioStreamWAV = audio.ambience(id)
  var data: PackedByteArray = stream.data
  var count: int = data.size()/2
  var peak: int = 0
  for i in range(count):
   peak = maxi(peak,absi(data.decode_s16(i*2)))
  check(count==88200 and stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and stream.loop_end==count and stream.loop_begin==0,"loop exato "+id)
  check(peak>100 and peak<=6554 and absi(data.decode_s16(0)-data.decode_s16(data.size()-2))<1500,"pico e continuidade "+id)
 check(audio.ambience("__missing__")==null,"ambiente desconhecido")
 check(audio.ambience_for(1)=="stone" and audio.ambience_for(2)=="forge" and audio.ambience_for(9)=="arcane","ambiente por capitulo")
 check(audio.attack_cue("arrow","poison")=="arrow" and audio.attack_cue("magic","fire")=="fire" and audio.attack_cue("heavy","heavy")=="heavy","lancamentos diferenciados")
 check(audio.reaction_cue("cancel")=="dodge" and audio.reaction_cue("shield")=="block","reacoes distintas")
 check(audio.fusion_cue("reaction")=="fusion_trap" and audio.fusion_cue("action")=="fusion_support" and audio.fusion_cue("combo")=="fusion_attack","fusoes distintas")
 var lab = load("res://duel_lab.tscn").instantiate()
 var sample: AudioStream = lab.sound_for("fusion_support")
 check(sample!=null and lab.sound_for("fusion_support")==sample,"cache de audio")
 check(lab.sound_for("__missing__")==null,"fallback de som ausente")
 lab.free()
 var visual = preload("res://scripts/duel/boss_visual.gd")
 var bar = ProgressBar.new()
 root.add_child(bar)
 bar.size = Vector2(200,40)
 var marker: ColorRect = visual.threshold(bar,Color.WHITE)
 check(is_equal_approx(bar.size.x,200.0) and is_equal_approx(marker.position.x+marker.size.x*0.5,bar.size.x*0.5) and is_equal_approx(marker.size.y,bar.size.y),"marcador central em 200")
 bar.size = Vector2(320,48)
 visual.place_threshold(bar,marker)
 check(is_equal_approx(bar.size.x,320.0) and is_equal_approx(marker.position.x+marker.size.x*0.5,bar.size.x*0.5) and is_equal_approx(marker.size.y,bar.size.y),"marcador central apos redimensionar")
 bar.free()

func test_duel_music() -> void:
 var music = preload("res://scripts/duel/duel_music.gd")
 var expected: Dictionary = {"battle":[378000,84],"boss":[330750,175],"victory":[88200,14],"defeat":[110250,13]}
 var hashes: Dictionary = {}
 for id in music.IDS:
  var score: Dictionary = music.score(id)
  var notes: Array = music.events(id)
  check(notes.size()==int(expected[id][1]),"arranjo de referencia "+id)
  check(music.duration_frames(id)==int(expected[id][0]),"duracao da partitura "+id)
  for note in notes:
   check(float(note[0])>=0.0 and float(note[1])>0.0 and float(note[0])+float(note[1])<=score.bars.size()*4.0 and int(note[2])>=0 and int(note[2])<=127,"evento musical valido "+id)
  var bytes: PackedByteArray = music.render_pcm(id)
  var stream: AudioStreamWAV = music.stream_from_pcm(id,bytes)
  var count: int = bytes.size()/2
  var peak: int = 0
  var active: int = 0
  for i in range(count):
   var sample: int = absi(bytes.decode_s16(i*2))
   peak = maxi(peak,sample)
   if sample>64:
    active += 1
  check(count==int(expected[id][0]) and peak>1000 and peak<=20317,"PCM musical sem saturacao "+id)
  check(active>count*0.5 and bytes.decode_s16(0)==0 and bytes.decode_s16(bytes.size()-2)==0,"conteudo e bordas "+id)
  check(stream!=null and stream.mix_rate==22050 and stream.format==AudioStreamWAV.FORMAT_16_BITS,"recurso musical "+id)
  if bool(score.loop):
   check(stream.loop_mode==AudioStreamWAV.LOOP_FORWARD and stream.loop_begin==0 and stream.loop_end==count,"loop exato "+id)
  else:
   check(stream.loop_mode==AudioStreamWAV.LOOP_DISABLED,"fanfarras nao repetem "+id)
  hashes[bytes.hex_encode().sha256_text()] = true
 check(hashes.size()==4,"quatro temas distintos")
 check(music.track_for("CONFRONTO",-1)=="battle" and music.track_for("CHEFE",-1)=="boss" and music.track_for("MINICHEFE",-1)=="boss","roteamento do combate")
 check(music.track_for("CHEFE",0)=="victory" and music.track_for("MINICHEFE",1)=="defeat","resultado substitui combate")
 check(music.render_pcm("__missing__").is_empty(),"partitura ausente segura")
 # A thread sintetiza PCM, e o recurso e criado fora dela.
 var worker = Thread.new()
 var error: Error = worker.start(music.render_pcm.bind("victory"))
 check(error==OK,"inicia sintese em thread")
 if error==OK:
  var threaded: PackedByteArray = worker.wait_to_finish()
  check(threaded.size()==88200*2 and threaded.hex_encode().sha256_text() in hashes,"resultado deterministico da thread")

func test_tutorial() -> void:
 var tutorial = preload("res://scripts/duel/tutorial.gd")
 var progress: Dictionary = {}
 var game = fixture()
 game.sides[0].hand = ["strike","action_heal","guard","double_cut","heavy"]
 game.sides[0].energy = 4
 var before: Dictionary = game.sides[0].duplicate(true)
 var events_before: Array = game.events.duplicate(true)
 var hint: Dictionary = tutorial.next_hint(game,progress)
 check(hint.lesson=="inspect" and hint.index==0 and hint.partner==-1,"primeira dica inspeciona ataque simples")
 check(game.sides[0]==before and game.events==events_before,"calcular dica nao modifica motor")
 progress["inspect"] = true
 hint = tutorial.next_hint(game,progress)
 check(hint.lesson=="attack" and game.invalid_reason(0,int(hint.index)).is_empty(),"ataque legal")
 tutorial.record_play(progress,Catalog.DATA.strike,-1)
 hint = tutorial.next_hint(game,progress)
 check(hint.lesson=="trap","nao sugere cura com HP cheio")
 game.sides[0].hp = 40
 hint = tutorial.next_hint(game,progress)
 check(hint.lesson=="action" and hint.id=="action_heal","cura quando util")
 tutorial.record_play(progress,Catalog.DATA.action_heal,-1)
 tutorial.record_play(progress,Catalog.DATA.guard,-1)
 game.sides[0].hand = ["double_cut","heavy"]
 hint = tutorial.next_hint(game,progress)
 check(hint.lesson=="fusion" and hint.index==0 and hint.partner==1 and game.fusion_reason(0,0,1).is_empty(),"fusao de duas cartas disponivel")
 game.sides[0].energy = 1
 hint = tutorial.next_hint(game,progress)
 check(hint.index==-1 and hint.lesson=="turn","nao sugere fusao sem energia")
 game.sides[0].energy = 4
 game.sides[0].attacked = true
 hint = tutorial.next_hint(game,progress)
 check(hint.index==-1,"nao sugere segundo ataque")
 game.sides[0].hand = ["guard","riposte","fusion_vengeful_defense"]
 hint = tutorial.next_hint(game,progress)
 check(hint.lesson=="fusion" and hint.card.type=="reaction","fusao de armadilha apos ataque")
 var trap_progress: Dictionary = {}
 tutorial.record_play(trap_progress,hint.card,int(hint.partner))
 check(trap_progress.get("trap",false) and trap_progress.get("fusion",false) and not trap_progress.has("attack"),"fusao conta pela categoria resultante")
 game.sides[0].field = [{"id":"guard","remaining":1},{"id":"guard","remaining":1},{"id":"guard","remaining":1}]
 hint = tutorial.next_hint(game,progress)
 check(hint.index==-1,"nao sugere armadilha sem espaco")
 game.sides[0].field.clear()
 game.sides[0].hand = ["action_heal","action_mana","fusion_reinvigoration"]
 game.sides[0].hp = 40
 hint = tutorial.next_hint(game,progress)
 check(hint.lesson=="fusion" and hint.card.type=="action","fusao de suporte")
 game.sides[0].action_used = true
 check(tutorial.next_hint(game,progress).index==-1,"respeita limite de suporte")
 game.sides[0].action_used = false
 game.active = 1
 check(tutorial.next_hint(game,progress).index==-1,"sem sugestoes durante turno inimigo")
 game.active = 0
 game.sides[0].hand = ["guard","riposte","fusion_vengeful_defense"]
 tutorial.record_play(progress,Catalog.fuse_cards("guard","riposte"),1)
 progress["turn"] = true
 check(tutorial.completed(progress)==6 and tutorial.next_hint(game,progress).lesson=="review","seis licoes concluidas")
 check(not tutorial.auto_active(true,0,false,false,progress),"concluir encerra destaque automatico")
 check(tutorial.auto_active(true,9,false,false,{}) and not tutorial.auto_active(true,10,false,false,{}) and not tutorial.auto_active(false,0,false,false,{}) and not tutorial.auto_active(true,0,true,false,{}) and not tutorial.auto_active(true,0,false,true,{}),"limites e preferencia de tutorial")
 # As escolhas nunca dependem das identidades de armadilhas ocultas.
 progress = {"inspect":true}
 game.sides[0].attacked = false
 game.sides[0].hand = ["strike","guard"]
 game.sides[1].field = [{"id":"guard","remaining":1}]
 hint = tutorial.next_hint(game,progress)
 game.sides[1].field = [{"id":"ward","remaining":3}]
 check(tutorial.next_hint(game,progress)==hint,"sugestao nao le armadilha oculta")

func test_deck_analysis() -> void:
 var analysis = preload("res://scripts/duel/deck_analysis.gd")
 var deck: Array = ["double_cut","heavy","strike","guard","riposte","action_heal",Catalog.FUSION_SEAL,"fusion_vengeful_defense","fusion_medicinal_guard"]
 var before: Array = deck.duplicate()
 var stats: Dictionary = analysis.overview(deck)
 check(stats.total==9 and stats.attack==2 and stats.combo==1 and stats.reaction==2 and stats.action==4,"categorias separadas")
 check(stats.total_energy==9 and is_equal_approx(stats.average,9.0/9.0),"custo base")
 check(stats.curve["0-1"]==6 and stats.curve["2-3"]==3,"curva por copias")
 check(stats.orphans.is_empty() and stats.fusion_types.attack==3 and stats.fusion_types.reaction==2 and stats.fusion_types.action==0,"receitas distintas por categoria")
 check(analysis.orphan("double_cut",["double_cut","guard"]) and not analysis.orphan("double_cut",deck),"combo sem material")
 var orphaned: Dictionary = analysis.overview(["double_cut","double_cut","guard"])
 check(orphaned.orphan_copies==2 and orphaned.orphans==["double_cut"],"conta copias orfas")
 check(analysis.relations("heavy",["double_cut","double_cut"]).size()==1,"sinergia sem duplicar receitas")
 check(analysis.matches("heavy","synergy",["double_cut"],{}) and analysis.matches("double_cut","combo",[],{}) and not analysis.matches("strike","combo",[],{}),"filtros estrategicos")
 check(analysis.matches("strike","cheap",[],{}) and not analysis.matches("heavy","cheap",[],{}),"filtro de energia")
 check(not analysis.matches("strike","free_copy",["strike"],{"strike":1}) and analysis.matches("strike","free_copy",["strike"],{"strike":2}),"copia livre respeita colecao")
 check(deck==before,"analise nao altera deck")
 var pair: Array = ["double_cut","heavy","guard"]
 var opening: Dictionary = analysis.opening(pair,3,2)
 # 3 maos: abertura+investida, abertura+guarda, investida+guarda.
 check(opening=={"hands":3,"attack":2,"pair":1,"affordable":0},"enumeracao de duas em tres, energia 3")
 opening = analysis.opening(pair,4,2)
 check(opening=={"hands":3,"attack":2,"pair":1,"affordable":1},"mesmo par acessivel com quatro energia")
 opening = analysis.opening(["guard","guard","riposte","fusion_vengeful_defense"],3,3)
 check(opening=={"hands":4,"attack":0,"pair":2,"affordable":2},"probabilidade conta iniciador e copias fisicas")
 opening = analysis.opening(["action_heal","guard"],2,2)
 check(opening=={"hands":1,"attack":0,"pair":0,"affordable":0},"sem iniciador nao ha fusao")
 opening = analysis.opening(["action_heal","guard","fusion_medicinal_guard"],2,3)
 check(opening=={"hands":1,"attack":0,"pair":1,"affordable":1},"fusao de armadilha nao conta como ataque")
 opening = analysis.opening(["action_heal","action_mana","fusion_reinvigoration"],2,3)
 check(opening=={"hands":1,"attack":0,"pair":1,"affordable":1},"fusao de suporte nao conta como ataque")
 check(analysis.opening(["guard"],3,5).hands==0,"mao impossivel")
 check(analysis.overview([]).average==0.0 and analysis.overview([],{"energy":6}).cap==11,"rascunho vazio e bonus de capacidade")
 check(is_equal_approx(analysis.percentage(1,4),25.0),"percentual")
 var original: Array = ["strike","strike","guard"]
 var revised: Array = ["guard","heavy","heavy"]
 var differences: Dictionary = analysis.deck_changes(original,revised)
 check(differences.added==[{"id":"heavy","count":2}] and differences.removed==[{"id":"strike","count":2}],"comparacao conta copias adicionadas e removidas")
 check(analysis.deck_changes(["strike","guard"],["guard","strike"])=={"added":[],"removed":[]},"comparacao ignora ordem")
 check(original==["strike","strike","guard"] and revised==["guard","heavy","heavy"],"comparacao nao modifica entradas")
 var opening_diff: Dictionary = analysis.opening_delta({"hands":4,"attack":1,"pair":2,"affordable":1},{"hands":4,"attack":3,"pair":1,"affordable":0})
 check(is_equal_approx(opening_diff.attack.delta,50.0) and is_equal_approx(opening_diff.pair.delta,-25.0) and is_equal_approx(opening_diff.affordable.delta,-25.0),"diferencas em pontos percentuais")
 check(analysis.opening_delta({"hands":0},opening).is_empty() and analysis.opening_delta(opening,{}).is_empty(),"comparacao sem mao valida indisponivel")
 for hero in Catalog.DECKS:
  var starter: Array = Catalog.DECKS[hero]
  var result: Dictionary = analysis.opening(starter)
  check(result.hands==15504,"combinacoes de mao inicial "+hero)
  check(result.attack>=0 and result.attack<=result.hands and result.affordable<=result.pair and result.pair<=result.hands,"limites das probabilidades "+hero)
  var reversed: Array = starter.duplicate()
  reversed.reverse()
  check(analysis.opening(reversed)==result,"probabilidade independente da ordem "+hero)

func test_training() -> void:
 var training = preload("res://scripts/duel/training.gd")
 var recipe: Dictionary = {"first":"double_cut","second":"heavy","card":Catalog.fuse_cards("double_cut","heavy")}
 for seed_value in range(12):
  var game = DuelEngine.new()
  game.setup(Catalog.DECKS.warrior,Catalog.DECKS.mage,seed_value)
  var original: Array = game.sides[0].hand+game.sides[0].draw
  original.sort()
  var rival_before: Dictionary = game.sides[1].duplicate(true)
  var rng_before: int = game.rng.state
  check(training.prepare(game,recipe),"prepara exercicio "+str(seed_value))
  var after: Array = game.sides[0].hand+game.sides[0].draw
  after.sort()
  check(after==original and game.sides[0].hand.size()==5 and game.sides[0].draw.size()==15,"conservacao de todas as copias "+str(seed_value))
  check(game.sides[0].hand.slice(0,2)==["double_cut","heavy"] and game.sides[0].energy==4,"par pronto "+str(seed_value))
  check(game.sides[1]==rival_before and game.rng.state==rng_before,"rival e RNG preservados "+str(seed_value))
  check(game.fusion_reason(0,0,1).is_empty() and game.play(0,0,1) and game.sides[0].hand.size()==3,"executa fusao com motor real "+str(seed_value))
 var game = fixture()
 var before: Array = game.sides.duplicate(true)
 check(training.prepare(game,{}) and game.sides==before,"duelo livre nao manipula mao")
 check(not training.prepare(game,{"first":"mage_channel","second":"fire"}) and game.sides==before,"par indisponivel nao modifica estado")
 game.sides[0].cap = 3
 before = game.sides.duplicate(true)
 check(not training.prepare(game,recipe) and game.sides==before,"custo acima da capacidade recusado")
 game = fixture()
 var trap: Dictionary = {"first":"guard","second":"riposte"}
 var trap_before: Array = game.sides.duplicate(true)
 check(not training.prepare(game,trap) and game.sides==trap_before,"treino sem iniciador rejeitado")
 var sealed_deck: Array = Catalog.DECKS.warrior.duplicate()
 sealed_deck[0] = "fusion_vengeful_defense"
 game.setup(sealed_deck,Catalog.DECKS.mage,123)
 check(training.prepare(game,trap) and game.play(0,0,1) and game.sides[0].field.size()==1 and game.sides[0].field[0].material=="riposte","exercicio de armadilha")
 var support_deck: Array = Catalog.DECKS.warrior.duplicate()
 support_deck[0] = "action_mana"
 support_deck[1] = "fusion_reinvigoration"
 game = DuelEngine.new()
 game.setup(support_deck,Catalog.DECKS.mage,42)
 check(training.prepare(game,{"first":"action_heal","second":"action_mana"}) and game.sides[0].hp==60 and game.play(0,0,1) and game.sides[0].hp==65,"exercicio de cura e suporte")
 check(training.recipes(["double_cut","heavy"],3).is_empty() and training.recipes(["double_cut","heavy"],4).size()==1,"filtra custo de receita do treino")
 for style in training.STYLES:
  check(AI.STYLES.has(style),"estilo existente "+style)

func test_tactical_planning() -> void:
 var game = fixture()
 game.sides[0].hand = ["action_focus","strike","guard"]
 game.sides[0].energy = 3
 game.sides[1].hp = 10
 var before: Array = game.sides.duplicate(true)
 var view: Dictionary = game.view_for(0)
 var view_before: Dictionary = view.duplicate(true)
 var plan: Dictionary = AI.choose_plan(view)
 check(plan.index==0 and plan.partner==-1 and plan.reason=="support_lethal","foco antes de ataque letal")
 check(game.sides==before and view==view_before,"planejamento nao modifica estado")
 check(game.play(0,int(plan.index),int(plan.partner)),"foco aceito pelo motor")
 plan = AI.choose_plan(game.view_for(0))
 check(plan.reason=="lethal" and game.play(0,int(plan.index),int(plan.partner)) and game.winner==0,"finaliza apos foco")
 game = fixture()
 game.sides[0].hand = ["action_mana","double_cut","heavy"]
 game.sides[0].energy = 3
 game.sides[1].hp = 25
 plan = AI.choose_plan(game.view_for(0))
 check(plan.index==0 and plan.partner==-1 and plan.reason=="support_lethal","recarga habilita fusao letal")
 check(game.play(0,int(plan.index),int(plan.partner)) and game.sides[0].energy==4,"recarga real")
 plan = AI.choose_plan(game.view_for(0))
 check(plan.partner>=0 and plan.reason=="lethal" and game.play(0,int(plan.index),int(plan.partner)) and game.winner==0,"finalizacao da fusao apos recarga")
 game = fixture()
 game.sides[0].hand = ["action_disarm","strike","guard"]
 game.sides[0].energy = 3
 game.sides[1].hp = 7
 game.sides[1].field = [{"id":"guard","remaining":1}]
 plan = AI.choose_plan(game.view_for(0))
 check(plan.index==0 and plan.reason=="support_lethal","remove ultima reacao antes de finalizar")
 game.sides[1].field = [{"id":"riposte","remaining":2}]
 check(AI.choose_plan(game.view_for(0))==plan,"identidade oculta nao muda o plano")
 check(game.play(0,int(plan.index),int(plan.partner)),"desarme real")
 plan = AI.choose_plan(game.view_for(0))
 check(plan.reason=="lethal" and game.play(0,int(plan.index),int(plan.partner)) and game.winner==0,"finaliza apos desarme")
 game = fixture()
 game.sides[0].hand = ["action_disarm","strike"]
 game.sides[0].energy = 3
 game.sides[1].hp = 7
 game.sides[1].field = [{"id":"guard","remaining":1},{"id":"ward","remaining":3}]
 plan = AI.choose_plan(game.view_for(0))
 check(plan.get("reason","")!="support_lethal" and plan.get("reason","")!="lethal","duas reacoes nao permitem certeza apos desarme unico")
 game = fixture()
 game.sides[0].hand = ["action_draw","action_focus"]
 game.sides[0].draw.clear()
 game.sides[0].energy = 4
 view = game.view_for(0)
 check(not AI.action_legal(Catalog.fuse_cards("action_draw","action_focus"),view.own,view.opponent,2),"suporte fundido respeita monte vazio")
 plan = AI.choose_plan(view)
 check(plan.index==-1 or (game.fusion_reason(0,int(plan.index),int(plan.partner)).is_empty() if int(plan.partner)>=0 else game.invalid_reason(0,int(plan.index)).is_empty()),"nao escolhe suporte fundido ilegal")
 check(AI.candidate_partners(["double_cut","heavy","heavy"],0,4)==[1],"materiais repetidos nao duplicam ramos")
 check(AI.candidate_partners(["guard","riposte"],0,3)==[-1] and AI.candidate_partners([Catalog.FUSION_SEAL],0,3).is_empty(),"IA não burla iniciador")
 check(AI.remaining_hand(["guard","riposte","fusion_vengeful_defense","strike"],0,1)==["strike"],"planejamento consome três cartas")
 var own: Dictionary = view.own
 var enemy: Dictionary = view.opponent
 var plain: float = AI.reaction_score(Catalog.DATA.riposte,"riposte",[{"id":"guard","remaining":1}],own,enemy)
 var covered: float = AI.reaction_score(Catalog.DATA.riposte,"riposte",[{"id":"guard","material":"riposte","remaining":1}],own,enemy)
 check(covered<plain,"contra-ataque fundido ja preparado reduz redundancia")
 check(not AI.triggers_overlap("magic","physical") and not AI.triggers_overlap("heavy","light") and AI.triggers_overlap("attack","magic"),"gatilhos diferentes nao recebem mesma penalidade")
 game = fixture()
 own = game.view_for(0).own
 var context: Dictionary = {"nodes":0,"fusion_values":{}}
 var preserved: float = AI.future_fusion_value(["double_cut","heavy"],1,own,context)
 check(preserved>0.0 and AI.future_fusion_value(["double_cut","heavy"],0,own,context)==0.0 and AI.future_fusion_value(["double_cut"],1,own,context)==0.0,"reserva considera par e energia do proximo turno")
 game.sides[0].hand = ["action_mana","action_focus","strike","double_cut","heavy","guard","riposte"]
 game.sides[0].energy = 9
 for style in AI.STYLES:
  view = game.view_for(0)
  before = game.sides.duplicate(true)
  plan = AI.choose_plan(view,style)
  check(int(plan.nodes)<=AI.MAX_NODES and game.sides==before,"busca limitada e pura "+style)
  check(AI.choose_plan(view,style)==plan,"decisao deterministica "+style)
  check(plan.index==-1 or (game.fusion_reason(0,int(plan.index),int(plan.partner)).is_empty() if int(plan.partner)>=0 else game.invalid_reason(0,int(plan.index)).is_empty()),"plano legal "+style)
 # Testa a previsao de recarga e cura sem consultar cartas ocultas.
 game = fixture()
 game.sides[0].hand = ["action_heal","action_mana","strike","fusion_reinvigoration"]
 game.sides[0].energy = 3
 game.sides[0].hp = 40
 view = game.view_for(0)
 own = view.own.duplicate(true)
 enemy = view.opponent.duplicate(true)
 AI.simulate_action(Catalog.fuse_cards("action_heal","action_mana"),own,enemy,["strike"])
 check(own.hp==45 and own.energy==3 and own.action_used and own.hand==["strike"],"simulacao de suporte fundido")
 check(game.play(0,0,1) and game.sides[0].hp==own.hp and game.sides[0].energy==own.energy,"simulacao confere com motor")

func test_duel_history() -> void:
 var history = preload("res://scripts/duel/duel_history.gd")
 var events: Array = [
  {"type":"prepared","side":1,"energy_after":2,"id":"ward","material":"mana_echo"},
  {"type":"expired","side":1,"id":"ward","material":"mana_echo"},
  {"type":"attack","side":0,"id":"double_cut","material":"heavy","energy_after":0},
  {"type":"reaction","side":1,"id":"guard","material":"riposte","first":true,"effect":"shield","value":8},
  {"type":"reaction","side":1,"id":"guard","material":"riposte","first":false,"effect":"counter","value":9},
  {"type":"damage","side":0,"source":1,"school":"counter","amount":9,"blocked":0,"hp_after":63},
  {"type":"damage","side":1,"source":0,"id":"double_cut","material":"heavy","amount":17,"blocked":8,"hp_after":55},
  {"type":"status_tick","side":1,"status":"burn","amount":3,"hp_after":52,"remaining":1},
  {"type":"heal","side":1,"amount":5,"hp_after":57},
  {"type":"fatigue","side":0,"amount":2,"hp_after":61},
  {"type":"sacrifice","side":0,"amount":4,"hp_after":57},
  {"type":"dispel","side":1,"id":"dodge","material":""},
  {"type":"turn","side":1,"round":1,"energy_after":3}
 ]
 var original: Array = events.duplicate(true)
 var report: Dictionary = history.build(events,events.size())
 check(report.rows.size()==events.size()+1 and report.visible_count==events.size(),"sequencia de todos os eventos")
 var serialized: String = JSON.stringify(report)
 check(not serialized.contains("ward") and not serialized.contains("mana_echo") and not serialized.contains("Barreira absorvente") and not serialized.contains("Barreira magica"),"preparo e expiracao inimigos nao revelam identidade")
 check(serialized.contains("Defesa vingativa") and serialized.contains("Corte combinado") and serialized.contains("Esquiva"),"fusoes ativadas e desarme publicos")
 check(report.totals[0].attacks==1 and report.totals[0].fusions==1 and report.totals[1].fusions==1 and report.totals[1].revealed==1,"fusao conta uma vez, nao por efeito")
 check(report.totals[1].prepared==1 and report.totals[1].blocked==8 and report.totals[1].healed==5,"totais observados")
 check(history.hp_lost(report.totals[0])==15 and history.hp_lost(report.totals[1])==20,"HP real sem duplicar contra-ataque")
 check(history.filtered(report.rows,"cards").size()==6 and history.filtered(report.rows,"health").size()==6,"filtros por categoria")
 var partial: Dictionary = history.build(events,2,0)
 check(partial.rows.size()==3 and partial.totals[0].fusions==0 and partial.rows[-1].title!="Vitória","nao antecipa eventos nem resultado")
 var complete: Dictionary = history.build(events,events.size(),0)
 check(complete.rows[-1].title=="Vitória" and complete.totals==report.totals,"resultado apos todos os eventos")
 check(events==original,"projecao nao altera eventos")
 var unknown: Dictionary = history.build([{"type":"private","side":1,"id":"ward","name":"segredo"}],1)
 check(unknown.rows.size()==1 and not JSON.stringify(unknown).contains("segredo"),"tipo privado desconhecido ignorado")
 var own_expiry: Dictionary = history.build([{"type":"expired","side":0,"id":"guard","material":"riposte"}],1)
 check(own_expiry.rows[-1].detail.contains("Defesa vingativa"),"expiracao propria pode identificar carta")
 var many: Array = []
 for i in range(50):
  many.append({"type":"energy","side":0,"amount":1,"energy_after":i})
 var rows: Array = history.build(many,50).rows
 var latest: Dictionary = history.page(rows,0)
 var middle: Dictionary = history.page(rows,1)
 var oldest: Dictionary = history.page(rows,999)
 check(latest.pages==3 and latest.rows.size()==18 and latest.rows[-1].sequence==50,"pagina mais recente")
 check(middle.rows.size()==18 and middle.rows[-1].sequence+1==latest.rows[0].sequence,"paginas sem duplicacao")
 check(oldest.index==2 and oldest.rows[0].sequence==0 and oldest.rows.size()==15,"limite da pagina mais antiga")
 check(history.page([],0).pages==1 and history.page([],0).rows.is_empty(),"filtro vazio seguro")

func test_result_receipt() -> void:
 var results = preload("res://scripts/duel/duel_result.gd")
 var attrs: Dictionary = {}
 for key in Champions.ATTRS:
  attrs[key] = 0
 var before: Dictionary = {"slots":[{"id":"hero","xp":190,"attributes":attrs},{}],"gold":50,"collection":{"guard":1},"unlocked":["warrior"],"challenges":[],"campaign_step":9}
 var after: Dictionary = before.duplicate(true)
 after.slots[0].xp = 240
 after.gold = 130
 after.collection.guard = 2
 after.collection.last_stand = 1
 after.unlocked.append("renegade")
 after.challenges.append(1)
 after.campaign_step = 10
 var old_copy: Dictionary = before.duplicate(true)
 var new_copy: Dictionary = after.duplicate(true)
 var receipt: Dictionary = results.receipt(before,after,0,["Carta: exemplo"])
 check(receipt.xp==50 and receipt.gold==80 and receipt.gold_after==130,"recibo usa diferencas reais")
 check(receipt.level_before==1 and receipt.level_after==2 and receipt.points==1,"nivel e pontos reais")
 check(receipt.cards.size()==2 and receipt.unlocked.size()==1 and receipt.challenges==[1] and receipt.campaign_before==9 and receipt.campaign_after==10,"recompensas adicionais")
 check(before==old_copy and after==new_copy,"recibo nao altera perfil")
 var duplicate: Dictionary = results.receipt(after,after,0)
 check(duplicate.xp==0 and duplicate.gold==0 and duplicate.cards.is_empty() and duplicate.unlocked.is_empty(),"nenhum premio ficticio em repeticao")
 var progress: Dictionary = results.level_progress(240)
 check(progress.level==2 and progress.current==40 and progress.needed==300 and progress.remaining==260,"progresso no nivel")
 progress = results.level_progress(Champions.threshold(Champions.MAX_LEVEL))
 check(progress.maxed and progress.remaining==0 and progress.needed==1,"nivel maximo sem divisao por zero")
 var game = fixture()
 var history = preload("res://scripts/duel/duel_history.gd")
 var events: Array = [{"type":"damage","side":1,"source":0,"amount":10,"blocked":5,"hp_after":62},{"type":"status_tick","side":1,"status":"burn","amount":3,"hp_after":59,"remaining":1},{"type":"fatigue","side":1,"amount":2,"hp_after":57}]
 var report: Dictionary = history.build(events,events.size())
 check(results.summary(game.view_for(0),report,false,false,{}).is_empty(),"duelo ativo nao tem resultado")
 game.winner = 0
 game.sides[1].hp = 0
 var summary: Dictionary = results.summary(game.view_for(0),report,false,true,receipt)
 check(summary.reward_state=="confirmed" and summary.fighters[1].loss==15 and summary.fighters[1].other_loss==2 and summary.fighters[1].blocked==5 and summary.fighters[1].hp==0,"resultado agrega perdas reais")
 check(not summary.fighters[1].has("hand") and not summary.fighters[1].has("field"),"resultado nao revela cartas")
 summary = results.summary(game.view_for(0),report,false,false,receipt)
 check(summary.reward_state=="pending" and summary.receipt.is_empty(),"recibo nao confirmado oculto")
 summary = results.summary(game.view_for(0),report,true,true,receipt)
 check(summary.reward_state=="training" and summary.receipt.is_empty(),"recibo de treino sempre vazio")
 check(results.tactical_review(summary).is_empty() and results.tactical_review({}).is_empty(),"sem dicas de derrota em vitoria ou duelo incompleto")
 game.winner = 1
 var review_events: Array = [
  {"type":"damage","side":1,"source":0,"amount":5,"blocked":18,"hp_after":67},
  {"type":"heal","side":1,"amount":12,"hp_after":72},
  {"type":"status_tick","side":0,"status":"burn","amount":9,"hp_after":63,"remaining":1},
  {"type":"fatigue","side":0,"amount":7,"hp_after":56},
  {"type":"sacrifice","side":0,"amount":20,"hp_after":36}
 ]
 var observed: Dictionary = history.build(review_events,review_events.size())
 var defeated: Dictionary = results.summary(game.view_for(0),observed,true,true,{})
 var defeated_before: Dictionary = defeated.duplicate(true)
 var review: Array = results.tactical_review(defeated)
 check(review.size()==2 and review[0].id=="blocked" and review[0].amount==18 and review[1].id=="healed" and review[1].amount==12,"prioriza dois maiores valores observados")
 check(defeated==defeated_before and defeated.fighters[0].fatigue==7 and defeated.fighters[0].sacrifice==20,"dicas nao alteram resultado nem confundem sacrificio com fadiga")
 observed = history.build([{"type":"status_tick","side":0,"status":"poison","amount":8,"hp_after":64,"remaining":1},{"type":"fatigue","side":0,"amount":8,"hp_after":56}],2)
 review = results.tactical_review(results.summary(game.view_for(0),observed,false,true,receipt))
 check(review.size()==2 and review[0].id=="status" and review[1].id=="fatigue","limiar e desempate deterministicos")
 observed = history.build([{"type":"sacrifice","side":0,"amount":30,"hp_after":42}],1)
 check(results.tactical_review(results.summary(game.view_for(0),observed,false,true,receipt)).is_empty(),"sacrificio isolado nao gera dica falsa de fadiga")
 var analysis = preload("res://scripts/duel/deck_analysis.gd")
 check(analysis.review_topics([{"id":"blocked"},{"id":"fatigue"},{"id":"blocked"},{"id":"status"}])==["blocked","status"],"topicos de carta excluem fadiga e duplicatas")
 check(analysis.tactical_options("shield_break",[],["blocked"],9).has("Perfuração"),"recomenda perfuracao real")
 check(analysis.tactical_options("action_cleanse",[],["status"],9).has("Purificação"),"recomenda purificacao real")
 check(analysis.tactical_options("warrior_execution",[],["healed"],9).has("Execução com vida baixa"),"recomenda execucao condicional")
 check(analysis.tactical_options("guard",[],["blocked","healed","status"],9).is_empty(),"nao sugere carta sem efeito relevante")
 check(analysis.tactical_options("samurai_edge",[],["blocked"],9).is_empty() and not analysis.tactical_options("samurai_edge",["strike"],["blocked"],9).is_empty(),"combo exige material no rascunho")
 check(analysis.tactical_options("samurai_edge",["strike"],["blocked"],1).is_empty(),"combo acima da capacidade nao recomendado")
 check(analysis.tactical_options("action_draw",["action_focus"],["fatigue"],9).is_empty(),"fadiga nao recomenda compra de cartas")
 check(analysis.tactical_options("action_disarm",[],["blocked"],9).has("Desarme de reações preparadas"),"desarme recomendado contra bloqueio")
 check(analysis.tactical_options("mage_unbind",[],["healed"],9).has("Desarme de reações preparadas"),"desarme recomendado contra cura por reacao")
 check(analysis.tactical_options("warrior_rend_guard",[],["blocked"],9).has("Remove reações restantes (se causar dano)"),"ruptura informa condicao de dano")
 var prism_options: Array[String] = analysis.tactical_options("mage_shattered_prism",["arcane"],["blocked"],9)
 check(prism_options.size()==1 and prism_options[0].contains("Remove reações restantes (se causar dano)"),"fusao de ruptura exige material e informa condicao")
 check(analysis.tactical_options("mage_shattered_prism",[],["blocked"],9).is_empty() and analysis.tactical_options("mage_shattered_prism",["arcane"],["blocked"],3).is_empty(),"ruptura por fusao respeita material e capacidade")
 check(analysis.tactical_options("action_disarm",[],["status","fatigue"],9).is_empty(),"desarme nao resolve efeitos ou fadiga")

func test_grimoire() -> void:
 var guide = preload("res://scripts/duel/grimoire.gd")
 var all: Array = guide.all_recipes()
 var initial: Dictionary = Catalog.starter_collection()
 check(all.size()==81 and guide.cards({},initial).size()==133,"catalogo completo")
 check(guide.collection_count(initial)==initial.size(),"progresso da colecao")
 check(guide.cards({"ownership":"owned"},initial).size()==initial.size(),"filtro possuidas")
 check(guide.cards({"ownership":"missing"},initial).size()==133-initial.size(),"filtro ausentes")
 check(guide.normalized("  PURIFICAÇÃO  ")=="purificacao","busca ignora acentos")
 check(guide.text_matches("Golpe","") and guide.text_matches("Golpe","   ") and guide.recipes(all,{},initial).size()==all.size(),"busca vazia nao elimina cartas ou receitas")
 check(guide.cards({"query":"purificação"},initial).has("action_cleanse"),"busca por nome")
 check(guide.cards({"type":"combo"},initial).has("double_cut") and not guide.cards({"type":"combo"},initial).has("heavy"),"tipo combo")
 check(not guide.cards({"hero":"warrior"},initial).has("mage_channel"),"exclusividade respeitada")
 check(guide.cards({"rarity":"legendary"},initial).has("last_stand"),"raridade")
 var profiles: Dictionary = {"tower_rewards":[],"challenges":[]}
 for id in Catalog.DATA:
  var source: Array = guide.sources(id,profiles)
  check(not source.is_empty() and source[0].contains(str(Catalog.price(id))),"fonte real de compra "+str(id))
 for recipe in all:
  check(Catalog.can_fuse(recipe.first,recipe.second) and Catalog.fuse_cards(recipe.first,recipe.second)==recipe.card,"receita real "+str(recipe.card.name))
  check(guide.related(recipe.first,all).has(recipe) and guide.related(recipe.second,all).has(recipe),"consulta de ambos materiais")
  for hero in Catalog.DECKS:
   check((hero in guide.compatible_classes(recipe))==(Catalog.allowed(recipe.first,hero) and Catalog.allowed(recipe.second,hero)),"compatibilidade "+str(hero))
 var sample: Array = guide.recipes(all,{"query":"defesa vingativa"},initial)
 check(sample.size()==1 and sample[0].card.type=="reaction" and guide.materials_owned(sample[0],{"guard":1,"riposte":1,"fusion_vengeful_defense":1}),"busca por resultado e materiais")
 check(not guide.materials_owned(sample[0],{"guard":1,"riposte":1}) and not guide.materials_owned(sample[0],{"guard":1}),"material ou iniciador ausente")
 check(guide.sources("strike",profiles).size()==2,"colecao inicial")
 check(guide.sources("shield_break",profiles).size()>=2,"recompensa de torre")
 check(guide.sources("action_cleanse",profiles).size()>=2,"recompensa da campanha")
 check(guide.sources("last_stand",profiles).size()>=3,"campanha e desafio")

func test_attribute_preview() -> void:
 var preview = preload("res://scripts/duel/attribute_preview.gd")
 var attrs: Dictionary = Champions.empty_attributes()
 var entry: Dictionary = {"class":"warrior","attributes":attrs,"xp":Champions.threshold(25),"deck":Catalog.DECKS.warrior.duplicate()}
 var before: Dictionary = entry.duplicate(true)
 var thresholds: Dictionary = {"strength":2,"intelligence":2,"resistance":1,"vitality":1,"recovery":1,"energy":3,"precision":1,"agility":3,"cunning":1,"technique":1}
 for key in Champions.ATTRS:
  var spec: Dictionary = preview.info(entry,key)
  check(spec.current==0 and spec.next==1 and spec.milestone==thresholds[key],"primeiro beneficio "+key)
  var one: Dictionary = {}
  one[key] = 1
  check(spec.next_value==preview.value(one,key),"valor do proximo ponto "+key)
  check(preview.value(spec.target_attrs,key)>spec.value and entry==before,"simula sem investir "+key)
  for amount in range(Champions.ATTR_LIMIT+1):
   var modified: Dictionary = before.duplicate(true)
   modified.attributes[key] = amount
   var step: Dictionary = preview.info(modified,key)
   check(step.current==amount and step.next<=Champions.ATTR_LIMIT,"limites "+key+str(amount))
   if int(step.milestone)>=0:
    check(preview.value(step.target_attrs,key)>step.value,"marco aumenta bonus "+key+str(amount))
    var earlier: Dictionary = modified.attributes.duplicate(true)
    earlier[key] = int(step.milestone)-1
    check(preview.value(earlier,key)==step.value,"primeiro marco real "+key+str(amount))
   else:
    check(step.target_attrs==modified.attributes,"nenhuma mudanca acima do teto "+key+str(amount))
 var strength: Dictionary = preview.info(entry,"strength")
 check(preview.card_value(Catalog.DATA.strike,strength.target_attrs,"strength")=="Dano 8","forca aumenta dano real")
 check(preview.card_value(Catalog.DATA.arcane,strength.target_attrs,"strength").is_empty(),"forca nao afeta magia")
 check(preview.card_value(Catalog.DATA.arcane,{"intelligence":2},"intelligence")=="Dano 8","inteligencia afeta magia")
 var trap: Dictionary = Catalog.fuse_cards("guard","riposte")
 check(preview.card_value(trap,{"resistance":3},"resistance")=="Bloqueio 11" and preview.card_value(trap,{"cunning":2},"cunning")=="Contra-ataque 11","efeitos separados da armadilha fundida")
 check(preview.card_value(Catalog.fuse_cards("action_heal","action_mana"),{"recovery":2},"recovery")=="Cura 7","cura da fusao de suporte")
 check(preview.card_value(Catalog.DATA.field_regeneration,{"recovery":2},"recovery").is_empty(),"recuperacao nao altera regeneracao")
 check(preview.card_value(Catalog.DATA.dodge,{"agility":6},"agility")=="3 turno(s)","esquiva dura mais")
 check(preview.card_value(Catalog.fuse_cards("double_cut","heavy"),{"technique":2},"technique")=="Dano 27","tecnica afeta fusao ofensiva")
 check(preview.card_value(Catalog.DATA.strike,{"technique":2},"technique").is_empty(),"tecnica nao afeta ataque simples")
 check(preview.card_value(Catalog.DATA.strike,{"precision":3},"precision")=="6% de crítico","chance de critico")
 check(preview.total("warrior",{"vitality":2},"vitality")==78 and preview.total("warrior",{"energy":3},"energy")==10,"HP e capacidade real")
 entry.attributes.agility = 6
 check(preview.info(entry,"agility").milestone==-1,"agilidade atinge teto de bonus antes do teto de atributo")
 entry.attributes.agility = 0
 var examples: Array = preview.examples(entry,"strength",strength.target_attrs)
 var seen_fusion: bool = false
 for item in examples:
  check(item.title!="Corte combinado" or not str(item.material).is_empty(),"nao apresenta combo isolado")
  if not str(item.material).is_empty():
   seen_fusion = true
 check(seen_fusion and not examples.is_empty(),"exemplos usam fusoes do baralho")
 var capacity: Dictionary = preview.capacity_preview(entry,{"energy":3})
 check(capacity.future>=capacity.current and capacity.future<=capacity.total,"capacidade considera custos reais")
 var game = DuelEngine.new()
 var mixed: Dictionary = {"strength":4,"intelligence":4,"recovery":2,"agility":3,"resistance":2,"technique":3,"cunning":2}
 game.setup(Catalog.DECKS.warrior,Catalog.DECKS.mage,42,72,62,mixed)
 for id in Catalog.DATA:
  var base_card: Dictionary = Catalog.DATA[id].duplicate(true)
  var adjusted: Dictionary = DuelEngine.adjust_card(base_card.duplicate(true),Champions.bonuses(mixed))
  check(adjusted==game.effective_card(0,id) and Catalog.DATA[id]==base_card,"simulacao e motor usam mesma regra "+id)

func test_attribute_ui() -> void:
 var lab = load("res://duel_lab.tscn").instantiate()
 lab.profile.path = "user://attribute-ui-"+Crypto.new().generate_random_bytes(8).hex_encode()+".save"
 root.add_child(lab)
 await process_frame
 if not lab.profile.create_champion(0,"warrior"):
  check(false,"cria campeao para simulacao")
  lab.queue_free()
  return
 var identity: String = lab.profile.data.slots[0].id
 lab.show_attributes(0)
 await process_frame
 await process_frame
 check(lab.root.find_child("AttributeGrid",true,false).get_child_count()==10 and lab.root.get_combined_minimum_size().x<=1232,"dez atributos em layout de consulta")
 lab.confirm_attribute(0,"strength",identity)
 check(lab.screen_mode=="attribute_confirm" and lab.root.find_child("ConfirmAttribute",true,false).disabled,"simula sem pontos, mas nao investe")
 lab.leave()
 check(lab.screen_mode=="attributes","Esc cancela simulacao")
 for i in range(5):
  check(lab.profile.record_duel(0,identity,"attribute-"+str(i),true,false)==40,"XP para teste de investimento")
 var saved: Dictionary = lab.profile.data.duplicate(true)
 var file_before: String = FileAccess.get_sha256(lab.profile.path)
 lab.show_attributes(0)
 lab.confirm_attribute(0,"strength",identity)
 check(not lab.root.find_child("ConfirmAttribute",true,false).disabled and lab.profile.data==saved and FileAccess.get_sha256(lab.profile.path)==file_before,"previa nao grava perfil")
 lab.leave()
 check(lab.profile.data==saved and FileAccess.get_sha256(lab.profile.path)==file_before,"cancelar conserva pontos")
 lab.confirm_attribute(0,"vitality",identity)
 lab.apply_attribute(0,"vitality",identity)
 check(lab.screen_mode=="attributes" and lab.profile.data.slots[0].attributes.vitality==1 and Champions.available(lab.profile.data.slots[0])==0,"confirmacao gasta exatamente um ponto")
 lab.apply_attribute(0,"vitality",identity)
 check(lab.profile.data.slots[0].attributes.vitality==1,"confirmacao antiga nao repete investimento")
 var loaded = Champions.new()
 loaded.path = lab.profile.path
 check(loaded.load_profile() and loaded.data.slots[0].attributes.vitality==1,"investimento salvo corretamente")
 var save_path: String = lab.profile.path
 lab.queue_free()
 await process_frame
 DirAccess.remove_absolute(save_path)
 if FileAccess.file_exists(save_path+".tmp"):
  DirAccess.remove_absolute(save_path+".tmp")

func test_balance_audit() -> void:
 var audit = preload("res://scripts/duel/balance_audit.gd")
 var scan: Dictionary = audit.scan()
 check(scan.cards.size()==133 and scan.recipes.size()==81,"auditoria cobre catalogo integral")
 check(scan.incompatible_recipes.is_empty() and scan.above_base_capacity.is_empty(),"todas receitas cabem na capacidade base e em alguma classe")
 var expected: Dictionary = {"warrior":[13502,5726,3751],"mage":[13502,5726,3751],"hunter":[14217,4570,3751],"samurai":[13502,5726,3751],"renegade":[14712,4570,2736]}
 for hero in audit.HEROES:
  var opening: Dictionary = scan.starters[hero].opening
  check(opening.hands==15504 and [opening.attack,opening.pair,opening.affordable]==expected[hero],"abertura exata "+hero)
 var first: Dictionary = audit.match_duel("warrior","mage",17)
 var repeated: Dictionary = audit.match_duel("warrior","mage",17)
 var swapped: Dictionary = audit.match_duel("mage","warrior",17)
 var mirror: Dictionary = audit.match_duel("mage","mage",101)
 check(first==repeated,"benchmark deterministico")
 for duel in [first,swapped,mirror]:
  check(duel.errors.is_empty() and duel.rounds<=audit.MAX_ROUNDS,"duelo de auditoria valido")
  check(duel.moves>=duel.fusions and duel.fusions==duel.fusion_types.attack+duel.fusion_types.action+duel.fusion_types.reaction,"contagem de fusoes")
  check(duel.winner in [0,1] or duel.timed_out,"resultado ou limite explicito")
 var report: Dictionary = audit.summarize([first,swapped,mirror])
 check(report.matches==3 and report.errors==0 and report.mirror_matches==1,"resumo separa espelho")
 check(report.classes.warrior.matches==2 and report.classes.mage.matches==2 and report.classes.warrior.first_matches==1 and report.classes.warrior.second_matches==1,"compara ambos lados")
 check(report.classes.warrior.wins+report.classes.warrior.losses+report.classes.warrior.unfinished==2,"denominador correto")
 check(report.completed+report.unfinished==3 and report.first_wins+report.second_wins==report.completed,"resultados completos")
 check(report.fusions==first.fusions+swapped.fusions+mirror.fusions,"agregacao de fusoes")

func test_balance_experiment() -> void:
 var audit = preload("res://scripts/duel/balance_audit.gd")
 var experiment = preload("res://scripts/duel/balance_experiment.gd")
 var original: Dictionary = Catalog.DECKS.duplicate(true)
 check(experiment.SEEDS.size()==16 and experiment.VARIANTS.size()==3,"amostra ampliada")
 for seed_value in experiment.SEEDS:
  check(seed_value not in audit.SEEDS,"semente fora da amostra exploratoria")
 for spec in experiment.VARIANTS:
  var deck: Array = experiment.variant_deck(spec)
  check(deck.size()==20 and deck.count(spec.remove)==original[spec.hero].count(spec.remove)-1 and deck.count(spec.add)==original[spec.hero].count(spec.add)+1,"uma troca legal "+spec.id)
  check(Catalog.DECKS==original,"variante nao altera baralhos reais")
 var game = fixture()
 game.sides[0].hand = ["guard","riposte","guard","heavy","fusion_vengeful_defense"]
 game.sides[0].energy = 3
 var before: Array = game.sides.duplicate(true)
 var options: Dictionary = audit.reaction_options(game,0)
 check(options.size()==1 and options.has(audit.recipe_id("guard","riposte")) and game.sides==before,"oportunidade legal sem duplicar copias")
 game.sides[0].energy = 2
 check(audit.reaction_options(game,0).is_empty(),"sem oportunidade quando falta energia")
 game.sides[0].energy = 3
 game.sides[0].field = [{"id":"ward","remaining":1},{"id":"dodge","remaining":1}]
 check(audit.reaction_options(game,0).size()==1,"fusao cabe no ultimo espaco")
 game.sides[0].field.append({"id":"guard","remaining":1})
 check(audit.reaction_options(game,0).is_empty(),"sem oportunidade quando campo cheio")
 var baseline: Dictionary = {}
 for other in audit.HEROES:
  if other=="warrior":
   continue
  for side in range(2):
   var first: String = "warrior" if side==0 else other
   var second: String = other if side==0 else "warrior"
   baseline[experiment.key(first,second,29)] = audit.match_duel(first,second,29)
 var comparison: Dictionary = experiment.compare(experiment.VARIANTS[0],baseline,[29])
 check(comparison.matches.size()==8 and comparison.totals.pairs==8 and comparison.totals.errors==0,"comparacao alterna posicao e adversario")
 check(comparison.totals.improved-comparison.totals.regressed==comparison.totals.candidate_wins-comparison.totals.baseline_wins,"diferenca pareada")
 check(comparison.totals.improved+comparison.totals.regressed+comparison.totals.unchanged+comparison.totals.inconclusive==8,"contabilidade dos pares")
 check(comparison.seats[0].pairs==4 and comparison.seats[1].pairs==4,"mesmo numero em cada posicao")
 for item in comparison.matches:
  var duel: Dictionary = item.candidate
  var metrics: Dictionary = duel.trap_metrics
  check(metrics.available<=metrics.decisions and metrics.one_slot<=metrics.available and metrics.selected<=metrics.available and metrics.selected_one_slot<=metrics.one_slot,"oportunidades observadas")
  check(metrics.selected==duel.fusion_types.reaction and metrics.selected==metrics.revealed+metrics.expired+metrics.dispelled+metrics.unresolved,"destino de cada fusao defensiva")
 check(Catalog.DECKS==original,"catalogo inalterado apos simulacoes")

func test_mage_balance_preset() -> void:
 var legacy: Dictionary = Catalog.starter_collection()
 var fresh: Dictionary = Catalog.new_account_collection()
 check(int(legacy.burning_bolt)==1 and int(fresh.burning_bolt)==2,"colecao nova inclui segunda Chama persistente")
 for id in legacy:
  check(int(fresh[id])>=int(legacy[id]),"colecao minima antiga preservada "+id)
 var original: Array = Catalog.DECKS.mage.duplicate()
 var improved: Array = Catalog.initial_deck("mage",fresh)
 check(improved.size()==20 and improved.count("ward")==1 and improved.count("burning_bolt")==2,"mago recebe variante testada")
 check(Catalog.valid_deck(improved,"mage",fresh) and Catalog.DECKS.mage==original,"variante legal sem alterar referencia")
 check(Catalog.initial_deck("mage",legacy)==original and Catalog.mage_balance_deck(original,legacy).is_empty(),"perfil antigo sem copia usa baralho legal")
 check(Catalog.mage_balance_deck(improved,fresh).is_empty(),"nao repete ajuste")
 for hero in Catalog.DECKS:
  if hero!="mage":
   check(Catalog.initial_deck(hero,fresh).count(Catalog.starter_activator(hero))==1 and Catalog.valid_deck(Catalog.initial_deck(hero,fresh),hero,fresh),"iniciador no baralho novo "+hero)
 var opening: Dictionary = preload("res://scripts/duel/deck_analysis.gd").opening(improved)
 check(opening.hands==15504 and opening.attack==13502 and opening.pair==5922 and opening.affordable==2736,"abertura com Chama concentrada e variante do mago")
 var profile = Champions.new()
 profile.path = "user://mage-balance-"+Crypto.new().generate_random_bytes(8).hex_encode()+".save"
 check(profile.create_champion(0,"mage") and profile.data.slots[0].deck==improved,"novo campeao usa variante")
 # Um save da versao anterior continua valido, sem exigir ou conceder copia.
 var old: Dictionary = profile.data.duplicate(true)
 old.collection = legacy.duplicate(true)
 old.slots[0].deck = original.duplicate()
 check(profile.write_profile(old),"save antigo permanece valido")
 var bytes_before: String = FileAccess.get_sha256(profile.path)
 var loaded = Champions.new()
 loaded.path = profile.path
 check(loaded.load_profile() and loaded.data==old and FileAccess.get_sha256(profile.path)==bytes_before,"carregamento antigo nao migra ou grava")
 check(loaded.create_champion(1,"mage") and loaded.data.slots[1].deck==original,"criacao em perfil antigo conserva legalidade")
 var old_decks: Array = loaded.data.slots.duplicate(true)
 var old_gold: int = int(loaded.data.gold)
 check(loaded.claim_fusion_seal() and not loaded.claim_fusion_seal() and loaded.data.slots==old_decks and loaded.data.gold==old_gold,"resgate gratuito único sem editar baralhos")
 DirAccess.remove_absolute(profile.path)
 if FileAccess.file_exists(profile.path+".tmp"):
  DirAccess.remove_absolute(profile.path+".tmp")

func test_reaction_cadence() -> void:
 var game = fixture()
 var view: Dictionary = game.view_for(0)
 var own: Dictionary = view.own
 var enemy: Dictionary = view.opponent
 var guard: Dictionary = Catalog.DATA.guard
 enemy.completed_turns = 8
 enemy.attack_history.total = 1
 enemy.attack_history.heavy = 1
 var sparse: float = AI.reaction_exposure(guard,own,enemy)
 enemy.attack_history.total = 8
 enemy.attack_history.heavy = 8
 var frequent: float = AI.reaction_exposure(guard,own,enemy)
 check(sparse<frequent and sparse>0.0 and frequent<1.0,"cadencia publica afeta chance de ativacao")
 var long: Dictionary = guard.duplicate(true)
 long.duration = 3
 check(AI.reaction_exposure(long,own,enemy)>frequent,"duracao aumenta janela de ativacao")
 enemy.hand_count = 0
 enemy.draw_count = 0
 check(AI.reaction_exposure(guard,own,enemy)==0.0,"sem cartas nao ha ataque a antecipar")
 enemy.hand_count = 5
 enemy.draw_count = 10
 var fused: Dictionary = Catalog.fuse_cards("guard","riposte")
 var field: Array = [{"id":"dodge","remaining":1},{"id":"dodge","remaining":1}]
 var total: float = 0.0
 for item in fused.fusion_effects:
  var single: Dictionary = fused.duplicate()
  single.erase("fusion_effects")
  single.effect = item.effect
  single.value = item.value
  total += AI.reaction_effect_score(single,"guard",field,own,enemy)
 check(is_equal_approx(AI.reaction_score(fused,"guard",field,own,enemy),total*0.93-2.0),"fusao sofre custo de um unico espaco")
 game.sides[0].hand = ["guard","riposte","heavy"]
 game.sides[0].energy = 3
 game.sides[1].field = [{"id":"ward","remaining":1}]
 view = game.view_for(0)
 var before: Dictionary = view.duplicate(true)
 var plan: Dictionary = AI.choose_plan(view,"defensive")
 check(view==before,"estimativa nao modifica visao publica")
 game.sides[1].field = [{"id":"riposte","remaining":1}]
 check(AI.choose_plan(game.view_for(0),"defensive")==plan,"cadencia nao consulta armadilhas ocultas")

func test_mage_balance_ui() -> void:
 var lab = load("res://duel_lab.tscn").instantiate()
 lab.profile.path = "user://mage-balance-ui-"+Crypto.new().generate_random_bytes(8).hex_encode()+".save"
 root.add_child(lab)
 await process_frame
 if not lab.profile.create_champion(0,"mage"):
  check(false,"cria mago para ajuste")
  lab.queue_free()
  return
 var identity: String = lab.profile.data.slots[0].id
 var original: Array = Catalog.DECKS.mage.duplicate()
 check(lab.profile.save_deck(0,identity,original),"restaura baralho original para teste")
 lab.open_deck_editor(0)
 await process_frame
 await process_frame
 var button: Button = lab.root.find_child("MageBalanceApply",true,false) as Button
 check(is_instance_valid(button) and not button.disabled,"editor oferece troca com copia livre")
 var before: Dictionary = lab.profile.data.duplicate(true)
 var file_before: String = FileAccess.get_sha256(lab.profile.path)
 lab.apply_mage_balance_hint()
 check(lab.draft_deck.count("burning_bolt")==2 and lab.draft_deck.count("ward")==1,"troca apenas uma carta do rascunho")
 check(lab.profile.data==before and FileAccess.get_sha256(lab.profile.path)==file_before,"ajuste nao compra ou salva")
 lab.open_deck_editor(0)
 check(lab.draft_deck==original,"descartar troca recupera baralho")
 var old: Dictionary = before.duplicate(true)
 old.collection = Catalog.starter_collection()
 check(lab.profile.write_profile(old),"perfil sem segunda copia")
 lab.open_deck_editor(0)
 button = lab.root.find_child("MageBalanceApply",true,false) as Button
 check(is_instance_valid(button) and button.disabled,"falta copia impede troca")
 lab.apply_mage_balance_hint()
 check(lab.draft_deck==original and lab.profile.data==old,"sem compra automatica")
 var save_path: String = lab.profile.path
 lab.queue_free()
 await process_frame
 DirAccess.remove_absolute(save_path)
 if FileAccess.file_exists(save_path+".tmp"):
  DirAccess.remove_absolute(save_path+".tmp")

func test_visual_presentation() -> void:
 var presentation = preload("res://scripts/duel/visual_presentation.gd")
 check(presentation.flight("arrow","arrow")=="flight_arrow","flecha usa spritesheet de voo")
 check(presentation.flight("magic","fire")=="flight_fire","magia de fogo usa projetil proprio")
 check(presentation.flight("arrow","poison")=="flight_poison","veneno usa projetil proprio")
 check(presentation.cast("magic","lightning")=="cast_lightning","lancamento de raio tem efeito")
 check(presentation.swing("heavy",false)=="swing_heavy","ataque pesado tem arco dedicado")
 check(presentation.swing("melee",true)=="swing_fusion","fusao tem arco dedicado")
 check(presentation.skin("__missing_hud__",StyleBoxFlat.new()) is StyleBoxFlat,"HUD ausente preserva fallback")

func test_composed_card_assets() -> void:
 var card_visual = preload("res://scripts/duel/card_visual.gd")
 var presentation = preload("res://scripts/duel/visual_presentation.gd")
 check(card_visual.scene_texture("__missing_card_scene__")==null,"composicao opcional ausente preserva icone")
 check(presentation.portrait("__missing_portrait__")==null,"retrato ausente nao gera arte substituta")
 check(presentation.portrait("warrior")!=null,"retrato original tem fallback na folha de sprite")
