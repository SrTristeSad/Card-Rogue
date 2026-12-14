extends Control
const Cards = preload("res://scripts/cards.gd")
const Progress = preload("res://scripts/progress.gd")
var progress = Progress.new()
var run_id: String = ""
var run_result: Dictionary = {}
var starting_potion: String = "heal"
var history_page: int = 0
var progress_return: String = "menu"
const Actor = preload("res://scripts/actor.gd")
const GameAudio = preload("res://scripts/game_audio.gd")
var game_audio = GameAudio.new()
var music_volume: int = 45
var effects_volume: int = 65
const MENU_EMBLEM = preload("res://assets/icon.svg")
const ARENA_CRYPT = preload("res://assets/arenas/crypt.svg")
const ARENA_FORGE = preload("res://assets/arenas/forge.svg")
const ARENA_SANCTUM = preload("res://assets/arenas/sanctum.svg")
var atmosphere_time: float = 0.0
var atmosphere_refresh: float = 0.0
const SETTINGS_PATH = "user://settings.cfg"
var fps_limit: int = 60
var ambient_particles: bool = true
var card_motion: bool = true
var confirm_cards: bool = OS.get_name() == "Android" or OS.get_name() == "iOS"
var preview_index: int = -1
var preview_card_id: String = ""
var guide_page: int = 0
var settings_return: String = "menu"
var settings_notice: String = ""
const GOLD = Color("dfbb77")
const INK = Color("eae3d5")
# Reliquias unicas, validas somente durante a expedicao.
const RELICS = {
 "ember": {"name":"Brasa arcana", "desc":"+1 energia no primeiro turno de cada combate."},
 "aegis": {"name":"Escudo antigo", "desc":"Comece cada combate com 8 de bloqueio."},
 "fang": {"name":"Presa afiada", "desc":"A primeira carta de dano direto de cada combate causa +4 de dano."},
 "heart": {"name":"Coracao de cristal", "desc":"Recupere ate 5 de vida apos cada vitoria."},
 "coin": {"name":"Moeda encantada", "desc":"Receba 5 de ouro adicional apos cada vitoria."},
 "tome": {"name":"Tomo perdido", "desc":"Compre 1 carta extra no primeiro turno de cada combate."},
 "needle": {"name":"Agulha rubra", "desc":"Aplique 3 de sangramento ao iniciar cada combate."},
 "lantern": {"name":"Lanterna", "desc":"Comece cada combate com 3 de foco para a proxima carta de dano direto."},
 "bracelet": {"name":"Bracelete", "desc":"Ganhe 3 de bloqueio no inicio de cada turno."},
 "herbs": {"name":"Ervas raras", "desc":"Recupere 6 HP adicionais ao descansar."}
}
# Configuracao de herois: manter o guerreiro original e reutilizar os sprites ja integrados.
const HEROES = {
 "warrior": {"name":"Guerreiro", "hp":72, "actor":"warrior",
  "summary":"Equilibrado: golpes fortes, guarda e cura.",
  "deck":["strike","strike","strike","strike","guard","guard","guard","guard","heavy","heal"]},
 "mage": {"name":"Mago", "hp":62, "actor":"wizard",
  "summary":"Fragil: sangramento, compra de cartas e magia.",
  "deck":["strike","strike","strike","guard","guard","draw","draw","poison","poison","heavy"]},
 "renegade": {"name":"Renegado", "hp":66, "actor":"demon",
  "summary":"Drena vida e converte sangramento em dano direto.",
  "deck":["strike","strike","guard","guard","guard","drain","drain","rupture","bloodguard","bloodclaw"]}
}
var deck: Array = []
var draw_pile: Array = []
var discard: Array = []
var hand: Array = []
var hero_id: String = "warrior"
var hp = 72
var max_hp = 72
var enemy_hp = 0
var enemy_max = 0
var enemy_name = ""
var enemy_id = ""
# ID de encontro separado do tipo de sala e do sprite. Novos inimigos
# reutilizam as folhas existentes sem alterar os arquivos de arte.
const ENEMIES = {
 "blood":{"name":"Monstro de sangue","room":"blood","actor":"blood","hp":32,"gold":15,"tint":"ffffff","pattern":[["attack",7],["attack",9],["heal",6]]},
 "stalker":{"name":"Perseguidor","room":"blood","actor":"warrior","hp":29,"gold":15,"tint":"aab6c7","pattern":[["double",4],["attack",10],["guard",6]]},
 "bloodspawn":{"name":"Cria de sangue","room":"blood","actor":"blood","hp":36,"gold":15,"tint":"9cc8b0","pattern":[["attack",6],["heal",8],["heavy",12]]},
 "demon":{"name":"Demonio","room":"demon","actor":"demon","hp":48,"gold":30,"tint":"ffffff","pattern":[["attack",10],["guard",12],["heavy",18]]},
 "sentinel":{"name":"Sentinela caido","room":"demon","actor":"warrior","hp":52,"gold":30,"tint":"d9aa83","pattern":[["guard",15],["double",7],["heavy",17]]},
 "warlock":{"name":"Bruxo abissal","room":"demon","actor":"wizard","hp":44,"gold":30,"tint":"b5e5a4","pattern":[["attack",11],["heal",7],["double",9]]},
 "hunter":{"name":"Cacador errante","room":"blood","actor":"warrior","hp":34,"gold":15,"tint":"a5c7dd","pattern":[["attack",9],["double",5],["guard",8]]},
 "acolyte":{"name":"Acolito da cripta","room":"blood","actor":"wizard","hp":31,"gold":15,"tint":"c5a1d8","pattern":[["guard",7],["attack",10],["heal",5]]},
 "executioner":{"name":"Carrasco da forja","room":"demon","actor":"demon","hp":50,"gold":30,"tint":"e3b487","pattern":[["heavy",17],["guard",10],["double",8]]},
 "wizard":{"name":"Mago maligno","room":"wizard","actor":"wizard","hp":78,"gold":60,"tint":"ffffff","pattern":[["attack",13],["guard",10],["heavy",16]],"phase2":[["attack",15],["double",8],["heavy",21]],"ending":"O selo arcano foi desfeito."},
 "warden":{"name":"Guardiao de ferro","room":"wizard","actor":"warrior","hp":88,"gold":60,"tint":"c3cbd6","pattern":[["guard",16],["attack",14],["heavy",19]],"phase2":[["double",9],["guard",12],["heavy",23]],"ending":"A fortaleza perdeu seu guardiao."},
 "bloodlord":{"name":"Soberano rubro","room":"wizard","actor":"demon","hp":80,"gold":60,"tint":"f1a4a4","pattern":[["attack",12],["heal",8],["double",7]],"phase2":[["heavy",19],["heal",10],["double",10]],"ending":"O dominio rubro foi interrompido."}
}
const COMMON_ENCOUNTERS = ["blood","stalker","bloodspawn"]
const ELITE_ENCOUNTERS = ["demon","sentinel","warlock"]
const BOSS_ENCOUNTERS = ["wizard","warden","bloodlord"]
const LATER_COMMON_ENCOUNTERS = ["hunter","acolyte"]
const LATER_ELITE_ENCOUNTERS = ["executioner"]
var block = 0
var bleed = 0
var energy = 3
var turn = 1
const NEW_ROUTE_LENGTH = 7
var stage = 0
var route_rows: Array = []
var route_history: Array[int] = []
var gold = 0
var relics: Array[String] = []
var first_damage_used: bool = false
var active_event: String = ""
var event_outcome: String = ""
var reward_options: Array = []
var reward_relic: String = ""
const POTION_CAPACITY = 3
const POTION_PRICE = 15
const MAX_COMBAT_ENERGY = 6
const POTIONS = {
 "heal": {"name":"Cura", "desc":"Recupera ate 12 HP.", "value":12, "color":"73ad83"},
 "energy": {"name":"Energia", "desc":"+2 energia neste turno (maximo 6).", "value":2, "color":"dfbb77"},
 "guard": {"name":"Protecao", "desc":"+12 bloqueio neste turno.", "value":12, "color":"91c7ef"},
 "power": {"name":"Poder", "desc":"+8 de dano na proxima carta de dano direto.", "value":8, "color":"e396ac"}
}
var potions: Array[String] = []
var shop_potion: String = ""
var reward_potion: String = ""
const SAVE_PATH = "user://expedition.save"
const SAVE_TEMP = "user://expedition.tmp"
const SAVE_BACKUP = "user://expedition.bak"
const SAVE_BACKUP_TEMP = "user://expedition.bak.tmp"
var recovered_checkpoint: bool = false
const SAVE_VERSION = 5
var save_error: String = ""
const EVENTS = {
 "chest": {"name":"Bau aprisionado", "story":"Um bau antigo repousa sobre uma placa de espinhos.", "choice":"Abrir o bau: perca 8 HP e receba 30 ouro"},
 "fountain": {"name":"Fonte esquecida", "story":"Uma fonte de agua luminosa exige uma oferenda.", "choice":"Oferecer 15 ouro: recupere ate 18 HP"},
 "altar": {"name":"Altar sombrio", "story":"Uma presenca oferece poder em troca de uma maldicao.", "choice":"Aceitar: ganhe uma reliquia e uma carta de maldicao"},
 "gamble": {"name":"Aposta do viajante", "story":"Um viajante oferece uma aposta de resultado incerto.", "choice":"Apostar: 50% de ganhar 25 ouro; senao perca 10 HP"}
}
const SHOP_REMOVE_PRICE = 15
const SHOP_UPGRADE_PRICE = 20
const SHOP_CARD_PRICE = 20
const MIN_DECK_SIZE = 5
var shop_stage: int = -1
var shop_stock: Array = []
var shop_removed: bool = false
var shop_upgraded: bool = false
var shop_message: String = ""
var phase = "menu"
var busy = false
var intent = 0
var intent_kind: String = "attack"
var enemy_block: int = 0
var boss_phase: int = 1
var focus_bonus: int = 0
var enemy_weak: int = 0
var player_actor
var enemy_actor
var hud: Control
var hand_ui: Control
var modal: Control
var effects: Node2D
var inspector: Control
var pending_draw_visual: int = 0
var inspection_source: String = "deck"
var inspection_filter: String = "all"
var inspection_page: int = 0
var status: Label
var info: Label
var end_button: Button
var combat_log = ""
var rng = RandomNumberGenerator.new()

func _ready() -> void:
 rng.randomize()
 progress.load_profile()
 load_settings()
 add_child(game_audio)
 game_audio.set_volumes(music_volume,effects_volume)
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 hud = Control.new()
 hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(hud)
 hand_ui = Control.new()
 hand_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(hand_ui)
 modal = Control.new()
 modal.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(modal)
 effects = Node2D.new()
 effects.z_index = 3
 add_child(effects)
 inspector = Control.new()
 inspector.z_index = 10
 inspector.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(inspector)
 show_menu()

# Atmosfera puramente visual: nunca consome o RNG da expedicao.
func _process(delta: float) -> void:
 var theme_id: String = "explore"
 if phase == "combat":
  theme_id = "boss" if enemy_room(enemy_id) == "wizard" else "battle"
 elif phase == "reward" or phase == "finished":
  theme_id = ""
 game_audio.update_theme(theme_id)
 if phase != "combat":
  return
 atmosphere_time = fposmod(atmosphere_time + delta, 60.0)
 atmosphere_refresh += delta
 if atmosphere_refresh >= (0.08 if ambient_particles else 0.16):
  atmosphere_refresh = 0.0
  queue_redraw()

func enemy_room(id: String) -> String:
 if ENEMIES.has(id):
  return str(ENEMIES[id]["room"])
 return ""

func arena_name() -> String:
 match enemy_room(enemy_id):
  "demon": return "FORJA ABISSAL"
  "wizard": return "SANTUARIO ARCANO"
 return "RUINAS DO CREPUSCULO"

func _draw() -> void:
 var texture: Texture2D = ARENA_CRYPT
 var accent: Color = Color("739a91")
 if phase == "combat":
  match enemy_room(enemy_id):
   "demon":
    texture = ARENA_FORGE
    accent = Color("de9657")
   "wizard":
    texture = ARENA_SANCTUM
    accent = Color("a39ad9") if boss_phase == 1 else Color("e18388")
 draw_rect(Rect2(0,0,1280,720),Color("171b28"))
 draw_texture_rect(texture,Rect2(0,0,1280,456 if phase=="combat" else 720),false)
 if phase == "combat":
  if enemy_room(enemy_id) == "wizard" and boss_phase == 2:
   draw_rect(Rect2(0,0,1280,456),Color(0.55,0.10,0.19,0.12))
  # Particulas pequenas e discretas atras dos combatentes.
  for i in range(28 if ambient_particles else 0):
   var speed: float = 8.0 + float(i%5)*2.0
   var x: float = fposmod(float(i*173)+sin(atmosphere_time*0.7+float(i))*20.0,1280.0)
   var y: float = 55.0+fposmod(float(i*59)-atmosphere_time*speed,260.0)
   var alpha: float = 0.16+0.14*(0.5+0.5*sin(atmosphere_time*1.3+float(i)))
   draw_rect(Rect2(floorf(x/4.0)*4.0,floorf(y/4.0)*4.0,4,4),Color(accent.r,accent.g,accent.b,alpha))
  # Sombras acompanham a posicao dos sprites durante investidas.
  for actor in [player_actor,enemy_actor]:
   if is_instance_valid(actor):
    draw_set_transform(Vector2(actor.position.x,350),0.0,Vector2(1.0,0.21))
    draw_circle(Vector2.ZERO,72.0,Color(0,0,0,0.36))
    draw_circle(Vector2.ZERO,48.0,Color(0,0,0,0.18))
  draw_set_transform(Vector2.ZERO)
 # Faixa de interface escura, mantendo o contraste das cartas.
 if phase != "combat":
  return
 draw_rect(Rect2(0,456,1280,264),Color("171923"))
 draw_rect(Rect2(0,456,1280,3),Color("0c1019"))
 draw_rect(Rect2(0,459,1280,2),accent.darkened(0.32))
 draw_rect(Rect2(0,461,1280,10),Color("202532"))
 draw_line(Vector2(175,476),Vector2(175,700),Color("313847"),2)
 draw_line(Vector2(1105,476),Vector2(1105,700),Color("313847"),2)

func clear_ui(node: Node) -> void:
 for child in node.get_children():
  node.remove_child(child)
  child.queue_free()

func label(parent: Node, content: String, pos: Vector2, dimensions: Vector2, font_size: int = 20, color: Color = INK) -> Label:
 var item = Label.new()
 item.text = content
 item.position = pos
 item.size = dimensions
 item.add_theme_font_size_override("font_size",font_size)
 item.add_theme_color_override("font_color",color)
 item.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(item)
 return item

func centered(parent: Node, content: String, pos: Vector2, dimensions: Vector2, font_size: int = 20, color: Color = INK) -> Label:
 var item = label(parent,content,pos,dimensions,font_size,color)
 item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 return item

func style(bg: Color, edge: Color) -> StyleBoxFlat:
 var s = StyleBoxFlat.new()
 s.bg_color = bg
 s.border_color = edge
 s.set_border_width_all(2)
 s.set_corner_radius_all(8)
 return s

func button(parent: Node, content: String, pos: Vector2, dimensions: Vector2, callback: Callable) -> Button:
 var b = Button.new()
 b.text = content
 b.position = pos
 b.size = dimensions
 b.add_theme_font_size_override("font_size",19)
 b.add_theme_stylebox_override("normal",style(Color("303845"),Color("91754d")))
 b.add_theme_stylebox_override("hover",style(Color("465366"),GOLD))
 b.add_theme_stylebox_override("pressed",style(Color("5c4e3b"),GOLD))
 b.pressed.connect(callback)
 parent.add_child(b)
 return b

func panel(title_text: String, subtitle: String) -> void:
 clear_ui(modal)
 var shade = ColorRect.new()
 shade.color = Color(0.06,0.08,0.12,0.76 if phase in ["menu","hero_selection","route"] else 0.90)
 shade.size = Vector2(1280,720)
 shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
 modal.add_child(shade)
 centered(modal,title_text,Vector2(100,96),Vector2(1080,60),44,GOLD)
 centered(modal,subtitle,Vector2(100,166),Vector2(1080,50),22)

func show_menu() -> void:
 phase = "menu"
 clear_ui(hud)
 clear_ui(hand_ui)
 remove_actors()
 panel("CARD ROGUE", "Alfa 0.0.44  |  Roguelike de cartas")
 centered(modal,"Monte seu baralho. Escolha seu caminho. Sobreviva.",Vector2(100,260),Vector2(1080,50),24)
 var emblem = TextureRect.new()
 emblem.texture = MENU_EMBLEM
 emblem.position = Vector2(596,10)
 emblem.size = Vector2(88,88)
 emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
 modal.add_child(emblem)
 var saved: Dictionary = read_checkpoint()
 menu_side_panels(saved)
 button(modal,"JOGAR | Campeoes e torres",Vector2(430,320),Vector2(420,72),open_duel_lab)
 if not saved.is_empty():
  button(modal,"Recuperar expedicao antiga" if recovered_checkpoint else "Continuar expedicao antiga",Vector2(440,403),Vector2(400,42),resume_run)
  button(modal,"Nova expedicao antiga",Vector2(440,450),Vector2(400,42),confirm_new_run)
 elif FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(SAVE_BACKUP):
  button(modal,"Nova expedicao antiga",Vector2(440,420),Vector2(400,52),confirm_new_run)
 else:
  button(modal,"Expedicao antiga (legado)",Vector2(440,420),Vector2(400,52),show_hero_selection)
 if not save_error.is_empty():
  centered(modal,save_error,Vector2(100,500),Vector2(1080,40),18,Color("f2a58c"))
 button(modal,"Perfil | Nivel %d" % progress.level(),Vector2(260,545),Vector2(360,52),open_progress.bind("menu"))
 button(modal,"Configuracoes",Vector2(660,545),Vector2(360,52),open_settings.bind("menu"))
 button(modal,"Guia da expedicao antiga",Vector2(460,610),Vector2(360,55),open_guide)
 queue_redraw()

func confirm_new_run() -> void:
 phase = "confirm_new"
 var warning: String = "O progresso salvo sera substituido ao escolher outro heroi."
 if not save_error.is_empty():
  warning = "Existe um salvamento ilegivel. Iniciar outra expedicao ira substitui-lo."
 panel("Nova expedicao", warning)
 button(modal,"Escolher novo heroi",Vector2(420,330),Vector2(440,65),show_hero_selection)
 button(modal,"Cancelar",Vector2(420,415),Vector2(440,65),show_menu)

func show_hero_selection() -> void:
 phase = "hero_selection"
 starting_potion = "heal"
 clear_ui(hud)
 clear_ui(hand_ui)
 remove_actors()
 panel("Escolha seu heroi", "Cada classe possui um baralho inicial e vida diferentes.")
 var ids: Array[String] = ["warrior", "mage", "renegade"]
 for i in range(ids.size()):
  var id: String = ids[i]
  var hero: Dictionary = HEROES[id]
  var x: float = 240.0 + i * 400.0
  var backdrop = Panel.new()
  backdrop.position = Vector2(x - 185, 235)
  backdrop.size = Vector2(370, 355)
  backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
  var accent: Color = hero_accent(id)
  backdrop.add_theme_stylebox_override("panel", style(Color("242b38"),accent.darkened(0.35)))
  modal.add_child(backdrop)
  var heading: Label = centered(modal, hero.name, Vector2(x-175, 248), Vector2(350, 42), 28, accent)
  heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
  var platform = Panel.new()
  platform.position = Vector2(x-126,300)
  platform.size = Vector2(252,124)
  platform.mouse_filter = Control.MOUSE_FILTER_IGNORE
  platform.add_theme_stylebox_override("panel",style(Color("171e2a"),accent.darkened(0.62)))
  modal.add_child(platform)
  var preview = Actor.new()
  modal.add_child(preview)
  preview.position = Vector2(x, 423)
  preview.configure(hero.actor, false)
  preview.scale *= 0.49
  if id == "mage":
   preview.modulate = Color("c2ddff")
  elif id == "renegade":
   preview.modulate = Color("c5b1f2")
  centered(modal, "%d VIDA | %d CARTAS | 3 ENERGIA" % [hero.hp,hero.deck.size()], Vector2(x-175, 432), Vector2(350, 35), 16,accent)
  var summary: Label = centered(modal, hero.summary, Vector2(x-175, 470), Vector2(350, 43), 16)
  summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  summary.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
  var select_button: Button = button(modal, "Jogar com " + hero.name, Vector2(x-160, 525), Vector2(320, 55), choose_hero.bind(id))
  select_button.add_theme_stylebox_override("normal",style(accent.darkened(0.72),accent))
 var potion_select = OptionButton.new()
 potion_select.position = Vector2(95,615)
 potion_select.size = Vector2(390,55)
 potion_select.add_theme_font_size_override("font_size",17)
 var choices: Array[String] = progress.unlocked_potions()
 for id in choices:
  potion_select.add_item("Pocao inicial: " + str(POTIONS[id]["name"]))
 potion_select.select(0)
 potion_select.item_selected.connect(func(index: int): starting_potion = choices[index])
 modal.add_child(potion_select)
 button(modal, "Voltar", Vector2(510, 615), Vector2(260, 55), show_menu)
 button(modal,"Desbloqueios",Vector2(815,615),Vector2(370,55),open_progress.bind("hero_selection"))
 queue_redraw()

func choose_hero(id: String) -> void:
 if phase != "hero_selection" or not HEROES.has(id):
  return
 hero_id = id
 new_run()

func new_run() -> void:
 run_id = Crypto.new().generate_random_bytes(16).hex_encode()
 run_result = {}
 enemy_id = ""
 var hero: Dictionary = HEROES[hero_id]
 deck = hero.deck.duplicate()
 max_hp = hero.hp
 hp = max_hp
 gold = 0
 relics.clear()
 potions.assign([starting_potion if progress.unlocked_potions().has(starting_potion) else "heal"])
 shop_potion = ""
 reward_potion = ""
 active_event = ""
 event_outcome = ""
 reward_options.clear()
 reward_relic = ""
 first_damage_used = false
 stage = 0
 shop_stage = -1
 shop_stock.clear()
 shop_removed = false
 shop_upgraded = false
 shop_message = ""
 generate_route()
 show_route()

# Mapa da expedicao: seis colunas ramificadas e um chefe nas novas partidas.
func generate_route() -> void:
 route_rows.clear()
 route_history.clear()
 var event_columns: Array[int] = [rng.randi_range(1,2),rng.randi_range(3,4)]
 for step in range(NEW_ROUTE_LENGTH-1):
  var rooms: Array = ["blood", "demon", "event" if event_columns.has(step) else "rest"]
  # Fisher-Yates com o RNG da expedicao.
  for i in range(rooms.size() - 1, 0, -1):
   var j: int = rng.randi_range(0, i)
   var tmp: String = rooms[i]
   rooms[i] = rooms[j]
   rooms[j] = tmp
  route_rows.append(rooms)
 route_rows.append(["wizard"])

func route_lane(column: int, index: int) -> int:
 return 1 if column == route_rows.size()-1 else index

func route_column_width() -> float:
 return 1160.0 / float(maxi(1,route_rows.size()))

func route_center(column: int, index: int) -> Vector2:
 return Vector2(60.0 + (float(column)+0.5)*route_column_width(), 284 + route_lane(column, index) * 100)

func route_connected(column: int, from_index: int, to_index: int, length: int = -1) -> bool:
 var total: int = route_rows.size() if length < 0 else length
 return column == total-2 or absi(from_index - to_index) <= 1

func route_available(column: int, index: int) -> bool:
 if column != stage or column < 0 or column >= route_rows.size():
  return false
 if index < 0 or index >= route_rows[column].size():
  return false
 if column == 0:
  return true
 if route_history.size() != column:
  return false
 return route_connected(column - 1, route_history[column - 1], index)

func select_room(index: int) -> void:
 if phase != "route" or inspector.get_child_count()>0 or not route_available(stage, index):
  return
 var room: String = route_rows[stage][index]
 route_history.append(index)
 if room == "rest":
  rest()
 elif room == "event":
  open_event()
 else:
  start_battle(choose_encounter(room))

func show_route() -> void:
 phase = "route"
 busy = false
 save_checkpoint()
 clear_ui(hud)
 clear_ui(hand_ui)
 remove_actors()
 panel("Mapa da expedicao", "Vida %d/%d   |   Ouro %d   |   Baralho: %d cartas" % [hp,max_hp,gold,deck.size()])
 button(modal,"Configuracoes",Vector2(65,30),Vector2(270,50),open_settings.bind("route"))
 button(modal,"Pocoes %d/%d" % [potions.size(),POTION_CAPACITY],Vector2(945,30),Vector2(270,50),open_potion_inventory)
 var node_width: float = minf(210.0,route_column_width()-14.0)
 var map_board = Panel.new()
 map_board.position = Vector2(48,220)
 map_board.size = Vector2(1184,309)
 map_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
 map_board.add_theme_stylebox_override("panel",style(Color(0.08,0.11,0.16,0.84),Color("6c604d")))
 modal.add_child(map_board)
 for column in range(route_rows.size()):
  var heading: String = "ETAPA %d" % (column+1)
  if column<stage:
   heading += " OK"
  elif column==stage:
   heading = "AGORA %d" % (column+1)
  centered(modal,heading,Vector2(route_center(column,0).x-node_width/2.0,221),Vector2(node_width,24),15,GOLD if column<=stage else Color("9aa5b4"))
 for column in range(route_rows.size()-1):
  for source in range(route_rows[column].size()):
   for target in range(route_rows[column + 1].size()):
    if not route_connected(column, source, target):
     continue
    var line = Line2D.new()
    var traversed: bool = route_history.size() > column + 1 and route_history[column] == source and route_history[column + 1] == target
    var next_edge: bool = stage == column + 1 and route_history.size() > column and route_history[column] == source
    line.default_color = Color("8ca995") if traversed else (GOLD if next_edge else Color("424954"))
    line.width = 5.0 if next_edge else (3.0 if traversed else 2.0)
    line.add_point(route_center(column, source))
    line.add_point(route_center(column + 1, target))
    modal.add_child(line)
 var names: Dictionary = {"blood":"Combate\nInimigo comum", "demon":"Elite\nReliquia + ouro", "rest":"Descanso\n+%d vida" % rest_healing(), "event":"Evento\nDesconhecido", "wizard":"CHEFE\nDesconhecido"}
 for column in range(route_rows.size()):
  for index in range(route_rows[column].size()):
   var id: String = route_rows[column][index]
   var visited: bool = column < route_history.size() and route_history[column] == index
   var available: bool = route_available(column, index)
   var caption: String = str(names[id])
   if visited:
    caption = str(names[id]).get_slice("\n",0)+"\nConcluido"
   var b: Button = button(modal,caption,route_center(column,index)-Vector2(node_width/2.0,35),Vector2(node_width,70),select_room.bind(index))
   b.add_theme_font_size_override("font_size",15 if route_rows.size()>4 else 19)
   b.disabled = not available
   var tint: Color = room_accent(id)
   b.add_theme_stylebox_override("normal",style(tint.darkened(0.65),GOLD))
   b.add_theme_stylebox_override("hover",style(tint.darkened(0.40),GOLD))
   b.add_theme_stylebox_override("pressed",style(tint.darkened(0.50),GOLD))
   b.add_theme_stylebox_override("disabled",style(tint.darkened(0.79),Color("8ca995") if visited else tint.darkened(0.40)))
   b.add_theme_color_override("font_disabled_color",Color("b6cfb6") if visited else Color("9aa5b4"))
 centered(modal,"Dourado: caminho disponivel  |  Verde: caminho concluido" if save_error.is_empty() else save_error,Vector2(100,534),Vector2(1080,32),18,INK if save_error.is_empty() else Color("f2a58c"))
 relic_strip(modal, Vector2(100, 570))
 button(modal,"Salvar e menu",Vector2(100,615),Vector2(255,58),save_and_menu)
 button(modal,"Ver baralho (%d)" % deck.size(),Vector2(925,615),Vector2(255,58),open_inspection.bind("deck"))
 if stage > 0 and stage < route_rows.size():
  button(modal,"Mercador  |  %d ouro" % gold,Vector2(450,615),Vector2(380,58),open_shop)
 queue_redraw()

# O sufixo + identifica uma copia melhorada, preservando sua arte e custo.
func base_card_id(id: String) -> String:
 return id.trim_suffix("+")

# Raridades inicialmente informativas: nao alteram chances nem precos.
func card_rarity(id: String) -> String:
 var base: String = base_card_id(id)
 if base == "curse":
  return "Maldicao"
 if base in ["cleave","shieldbash","arcane","bloodrite","meditate","firstaid","rupture"]:
  return "Rara"
 if base in ["heavy","draw","fortify","combo","sharpen","brace","hex","feint","drain","bloodguard"]:
  return "Incomum"
 return "Comum"

func rarity_color(id: String) -> Color:
 match card_rarity(id):
  "Rara": return Color("e9bc66")
  "Incomum": return Color("85c2e1")
  "Maldicao": return Color("c6a0e0")
 return Color("d3d8d9")

func card_data(id: String) -> Dictionary:
 if base_card_id(id) == "curse":
  return {"name":"Maldicao","cost":99,"kind":"curse","value":0,"desc":"Nao pode ser jogada. Ocupa espaco na mao.","frame":"purple"}
 var d: Dictionary = Cards.DATA[base_card_id(id)].duplicate()
 if not id.ends_with("+"):
  return d
 d["name"] = str(d["name"]) + "+"
 var kind: String = d["kind"]
 var bonus: int = 1 if kind == "draw" else (3 if kind in ["attack","block","pierce"] else 2)
 var value: int = int(d["value"]) + bonus
 d["value"] = value
 match kind:
  "attack": d["desc"] = "Cause %d de dano." % value
  "block": d["desc"] = "Ganhe %d de bloqueio." % value
  "heal": d["desc"] = "Recupere %d de vida." % value
  "draw": d["desc"] = "Compre %d cartas." % value
  "poison": d["desc"] = "Aplique %d de sangramento." % value
  "combo": d["desc"] = "%d de dano e %d de bloqueio." % [value,value]
  "focus": d["desc"] = "+%d de dano na proxima carta de dano direto." % value
  "weak": d["desc"] = "Reduz em %d cada golpe da proxima acao ofensiva." % value
  "pierce": d["desc"] = "%d de dano ignorando escudo." % value
  "block_draw": d["desc"] = "%d de bloqueio e compre 1 carta." % value
  "attack_draw": d["desc"] = "%d de dano e compre 1 carta." % value
  "drain": d["desc"] = "%d de dano. Cura metade do dano real." % value
  "rupture": d["desc"] = "%d dano. Consome ate 4 sangramentos: +2 dano por ponto." % value
  "blood_guard": d["desc"] = "%d bloqueio e 2 sangramentos." % value
 return d

func can_upgrade_card(id: String) -> bool:
 return base_card_id(id) != "curse" and not id.ends_with("+")

func open_shop() -> void:
 if phase != "route" or inspector.get_child_count()>0 or stage < 1 or stage >= route_rows.size():
  return
 if shop_stage != stage:
  shop_stage = stage
  var choices: Array = Cards.rewards_for(hero_id)
  shuffle_run(choices)
  shop_stock = choices.slice(0,3)
  shop_potion = random_potion()
  shop_removed = false
  shop_upgraded = false
  shop_message = "Estoque desta etapa. Escolha com cuidado."
 show_shop()

func show_shop() -> void:
 phase = "shop"
 save_checkpoint()
 panel("Mercador", "Etapa %d  |  %d ouro  |  %d cartas" % [stage+1,gold,deck.size()])
 var potion_offer: String = "Pocao vendida" if shop_potion.is_empty() else "%s | %d ouro" % [POTIONS[shop_potion]["name"],POTION_PRICE]
 var potion_button: Button = button(modal,potion_offer,Vector2(65,30),Vector2(270,50),buy_shop_potion)
 potion_button.disabled = shop_potion.is_empty() or gold < POTION_PRICE or potions.size() >= POTION_CAPACITY
 if not shop_potion.is_empty():
  potion_button.tooltip_text = POTIONS[shop_potion]["desc"]
  var offer_hint: String = potion_status(shop_potion) if gold>=POTION_PRICE else "Ouro insuficiente"
  if potions.size()>=POTION_CAPACITY:
   offer_hint = "Bolsa cheia"
  centered(modal,offer_hint,Vector2(40,82),Vector2(320,30),14,INK)
 button(modal,"Pocoes %d/%d" % [potions.size(),POTION_CAPACITY],Vector2(945,30),Vector2(270,50),open_potion_inventory)
 centered(modal, "Cartas a venda", Vector2(80,225),Vector2(660,36),23,GOLD)
 for i in range(shop_stock.size()):
  var id: String = shop_stock[i]
  var x: float = 135.0 + i * 200.0
  var stand = Panel.new()
  stand.position = Vector2(x-22,266)
  stand.size = Vector2(176,303)
  stand.mouse_filter = Control.MOUSE_FILTER_IGNORE
  stand.add_theme_stylebox_override("panel",style(Color("222935"),Color("77654b") if id.is_empty() else rarity_color(id).darkened(0.45)))
  modal.add_child(stand)
  if id.is_empty():
   centered(modal,"VENDIDA",Vector2(x,335),Vector2(132,60),19,GOLD)
  else:
   make_card(modal,id,Vector2(x,275),buy_shop_card.bind(i),gold < SHOP_CARD_PRICE)
   var purchase: Button = button(modal,("Comprar: %d" % SHOP_CARD_PRICE) if gold>=SHOP_CARD_PRICE else "Faltam %d ouro" % (SHOP_CARD_PRICE-gold),Vector2(x-14,510),Vector2(160,48),buy_shop_card.bind(i))
   purchase.add_theme_font_size_override("font_size",16)
   purchase.disabled = gold < SHOP_CARD_PRICE
 var service_panel = Panel.new()
 service_panel.position = Vector2(760,230)
 service_panel.size = Vector2(440,345)
 service_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
 service_panel.add_theme_stylebox_override("panel",style(Color("242b38"),Color("716046")))
 modal.add_child(service_panel)
 centered(modal,"Servicos do baralho",Vector2(775,245),Vector2(410,40),23,GOLD)
 var selection = OptionButton.new()
 selection.position = Vector2(785,300)
 selection.size = Vector2(390,48)
 selection.add_theme_font_size_override("font_size",19)
 for i in range(deck.size()):
  var id: String = deck[i]
  var d: Dictionary = card_data(id)
  selection.add_item("%02d. %s" % [i+1,d["name"]],i)
 modal.add_child(selection)
 if deck.size() > 0:
  selection.select(0)
 var remove_button: Button = button(modal,"Remover carta  |  %d ouro" % SHOP_REMOVE_PRICE,Vector2(785,365),Vector2(390,52),shop_service.bind(selection,false))
 var upgrade_button: Button = button(modal,"Melhorar carta  |  %d ouro" % SHOP_UPGRADE_PRICE,Vector2(785,430),Vector2(390,52),shop_service.bind(selection,true))
 if shop_removed:
  remove_button.text = "Remocao utilizada nesta etapa"
 if shop_upgraded:
  upgrade_button.text = "Melhoria utilizada nesta etapa"
 remove_button.disabled = shop_removed or gold < SHOP_REMOVE_PRICE or deck.size() <= MIN_DECK_SIZE
 upgrade_button.disabled = shop_upgraded or gold < SHOP_UPGRADE_PRICE or deck.is_empty() or not can_upgrade_card(str(deck[0]))
 var service_hint: Label = centered(modal,shop_upgrade_hint(str(deck[0])) if not deck.is_empty() else "",Vector2(775,490),Vector2(410,76),16,GOLD)
 service_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 service_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 selection.item_selected.connect(func(index: int):
  if index<0 or index>=deck.size():
   return
  upgrade_button.disabled = shop_upgraded or gold < SHOP_UPGRADE_PRICE or not can_upgrade_card(str(deck[index]))
  service_hint.text = shop_upgrade_hint(str(deck[index]))
 )
 centered(modal,shop_message if save_error.is_empty() else save_error,Vector2(100,580),Vector2(1080,35),18,INK if save_error.is_empty() else Color("f2a58c"))
 button(modal,"Voltar ao mapa",Vector2(465,630),Vector2(350,55),leave_shop)
 button(modal,"Ver baralho",Vector2(855,630),Vector2(250,55),open_inspection.bind("deck"))
 queue_redraw()

func leave_shop() -> void:
 if phase == "shop" and inspector.get_child_count()==0:
  show_route()

func buy_shop_card(index: int) -> void:
 if phase != "shop" or inspector.get_child_count()>0 or shop_stage != stage or index < 0 or index >= shop_stock.size():
  return
 var id: String = shop_stock[index]
 if id.is_empty() or gold < SHOP_CARD_PRICE:
  return
 gold -= SHOP_CARD_PRICE
 deck.append(id)
 shop_stock[index] = ""
 shop_message = "Comprou " + str(card_data(id)["name"]) + "."
 show_shop()

func shop_service(selection: OptionButton, upgrade: bool) -> void:
 if phase != "shop" or inspector.get_child_count()>0 or shop_stage != stage or not is_instance_valid(selection):
  return
 if selection.get_parent() != modal or selection.is_queued_for_deletion():
  return
 var index: int = selection.selected
 if index < 0 or index >= deck.size():
  return
 var id: String = deck[index]
 if upgrade:
  if shop_upgraded or gold < SHOP_UPGRADE_PRICE or not can_upgrade_card(id):
   return
  gold -= SHOP_UPGRADE_PRICE
  deck[index] = id + "+"
  shop_upgraded = true
  shop_message = "Melhoria: " + str(card_data(deck[index])["name"])
 else:
  if shop_removed or gold < SHOP_REMOVE_PRICE or deck.size() <= MIN_DECK_SIZE:
   return
  gold -= SHOP_REMOVE_PRICE
  deck.remove_at(index)
  shop_removed = true
  shop_message = "Carta removida: " + str(card_data(id)["name"])
 show_shop()

# Eventos consomem uma etapa, mesmo quando a oferta e recusada.
func open_event() -> void:
 if phase != "route" or stage >= route_rows.size()-1 or route_history.size() != stage + 1:
  return
 if route_rows[stage][route_history[stage]] != "event":
  return
 phase = "event"
 var pool: Array = EVENTS.keys()
 active_event = pool[rng.randi_range(0,pool.size()-1)]
 show_event()

func show_event() -> void:
 phase = "event"
 save_checkpoint()
 var data: Dictionary = EVENTS[active_event]
 panel(data["name"], "Vida %d/%d   |   Ouro %d" % [hp,max_hp,gold])
 var event_frame = Panel.new()
 event_frame.position = Vector2(145,230)
 event_frame.size = Vector2(990,234)
 event_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
 event_frame.add_theme_stylebox_override("panel",style(Color("222935"),room_accent("event").darkened(0.25)))
 modal.add_child(event_frame)
 var story: Label = centered(modal,data["story"],Vector2(160,238),Vector2(960,65),23)
 story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 story.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 var accept: Button = button(modal,data["choice"],Vector2(180,312),Vector2(920,68),resolve_event.bind(true))
 var hint: Label = centered(modal,event_hint(active_event),Vector2(180,389),Vector2(920,62),18,GOLD)
 hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 if active_event == "fountain" and gold < 15:
  accept.disabled = true
  hint.text = "Ouro insuficiente: faltam %d." % (15-gold)
  hint.add_theme_color_override("font_color",Color("f2a58c"))
 if active_event == "altar" and relics.size() >= RELICS.size():
  accept.disabled = true
  hint.text = "Voce ja possui todas as reliquias."
  hint.add_theme_color_override("font_color",Color("f2a58c"))
 button(modal,"Seguir sem aceitar",Vector2(380,485),Vector2(520,65),resolve_event.bind(false))
 show_save_warning(modal,Vector2(100,580))
 queue_redraw()

func resolve_event(accept: bool) -> void:
 if phase != "event" or not EVENTS.has(active_event):
  return
 if accept and active_event == "fountain" and gold < 15:
  return
 if accept and active_event == "altar" and relics.size() >= RELICS.size():
  return
 # Bloqueia chamadas repetidas antes de aplicar qualquer efeito.
 phase = "event_result"
 var result: String = "Voce seguiu em frente sem aceitar a oferta."
 if accept:
  match active_event:
   "chest":
    hp = maxi(0,hp-8)
    gold += 30
    result = "Os espinhos feriram voce. O bau continha 30 ouro."
   "fountain":
    gold -= 15
    var healed: int = mini(18,max_hp-hp)
    hp += healed
    result = "A fonte recuperou %d HP." % healed
   "altar":
    var acquired: String = grant_elite_relic()
    deck.append("curse")
    result = "Reliquia obtida: %s. Uma Maldicao entrou no baralho." % RELICS[acquired]["name"]
   "gamble":
    if rng.randi_range(0,1) == 0:
     gold += 25
     result = "Voce venceu a aposta e recebeu 25 ouro."
    else:
     hp = maxi(0,hp-10)
     result = "Voce perdeu a aposta e sofreu 10 de dano."
 active_event = ""
 if hp <= 0:
  finish_run(false)
  return
 stage += 1
 event_outcome = result
 show_event_result()

func show_event_result() -> void:
 phase = "event_result"
 save_checkpoint()
 panel("Resultado do evento","Vida %d/%d   |   Ouro %d   |   Baralho: %d cartas" % [hp,max_hp,gold,deck.size()])
 var result_frame = Panel.new()
 result_frame.position = Vector2(145,238)
 result_frame.size = Vector2(990,185)
 result_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
 result_frame.add_theme_stylebox_override("panel",style(Color("222935"),room_accent("event").darkened(0.25)))
 modal.add_child(result_frame)
 var outcome: Label = centered(modal,event_outcome,Vector2(160,265),Vector2(960,115),25,GOLD)
 outcome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 outcome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 button(modal,"Continuar expedicao",Vector2(380,465),Vector2(520,65),finish_event)
 show_save_warning(modal,Vector2(100,580))
 queue_redraw()

func finish_event() -> void:
 if phase == "event_result":
  show_route()

func rest_healing() -> int:
 return 12 + (6 if relics.has("herbs") else 0)

func rest() -> void:
 hp = mini(max_hp,hp+rest_healing())
 stage += 1
 show_route()

func remove_actors() -> void:
 clear_ui(effects)
 for a in [player_actor,enemy_actor]:
  if is_instance_valid(a):
   if a.get_parent() == self:
    remove_child(a)
   a.queue_free()
 player_actor = null
 enemy_actor = null

# A tira de reliquias pode ser consultada por clique/toque ou pelo tooltip.
func relic_strip(parent: Node, at: Vector2) -> void:
 label(parent,"RELIQUIAS",at,Vector2(125,32),17,GOLD)
 if relics.is_empty():
  label(parent,"Nenhuma",at + Vector2(130,0),Vector2(150,32),17)
  return
 for i in range(relics.size()):
  var id: String = relics[i]
  var data: Dictionary = RELICS[id]
  var item = Button.new()
  var slot_width: float = minf(205.0,(1280.0-at.x-155.0)/float(relics.size()))
  item.text = str(data["name"]) if slot_width>=155.0 else "Rel. %d" % (i+1)
  item.tooltip_text = str(data["name"]) + "\n" + str(data["desc"])
  item.position = at + Vector2(130+i*slot_width,0)
  item.size = Vector2(slot_width-6.0,32)
  item.add_theme_font_size_override("font_size",14 if slot_width<185.0 else 15)
  item.add_theme_stylebox_override("normal",style(Color("302b25"),Color("94774e")))
  item.pressed.connect(show_relic_hint.bind(parent,id,at))
  parent.add_child(item)

func show_relic_hint(parent: Node, id: String, at: Vector2) -> void:
 if not is_instance_valid(parent) or not RELICS.has(id):
  return
 var old: Node = parent.get_node_or_null("RelicHint")
 if old != null:
  parent.remove_child(old)
  old.queue_free()
 var hint = Panel.new()
 hint.name = "RelicHint"
 hint.position = at + Vector2(130,36 if at.y<60 else -54)
 hint.size = Vector2(630,48)
 hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
 hint.add_theme_stylebox_override("panel",style(Color("202632"),GOLD))
 parent.add_child(hint)
 var description: Label = centered(hint,"%s: %s" % [RELICS[id]["name"],RELICS[id]["desc"]],Vector2(8,0),Vector2(614,48),15)
 description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 var fade: Tween = hint.create_tween()
 fade.tween_interval(3.0)
 fade.tween_property(hint,"modulate:a",0.0,0.25)
 fade.tween_callback(hint.queue_free)

func grant_elite_relic() -> String:
 var pool: Array = []
 for id in RELICS.keys():
  if not relics.has(id):
   pool.append(id)
 if pool.is_empty():
  return ""
 var chosen: String = pool[rng.randi_range(0,pool.size()-1)]
 relics.append(chosen)
 return chosen

func turn_energy() -> int:
 return 3 + (1 if turn == 1 and relics.has("ember") else 0)

func encounter_pool(room: String, column: int, length: int) -> Array:
 # Checkpoints antigos de quatro etapas mantem os inimigos originais.
 if length == 4:
  return [room]
 var base: Array = BOSS_ENCOUNTERS if room=="wizard" else (COMMON_ENCOUNTERS if room=="blood" else ELITE_ENCOUNTERS)
 var pool: Array = base.duplicate()
 if column>=2:
  if room=="blood":
   pool.append_array(LATER_COMMON_ENCOUNTERS)
  elif room=="demon":
   pool.append_array(LATER_ELITE_ENCOUNTERS)
 return pool

func choose_encounter(room: String) -> String:
 var options: Array = encounter_pool(room,stage,route_rows.size())
 if options.size()==1:
  return str(options[0])
 # Evita repetir o ultimo inimigo enfrentado, mesmo apos descanso/evento.
 options.erase(enemy_id)
 return str(options[rng.randi_range(0,options.size()-1)])

func encounter_health(id: String, column: int, length: int) -> int:
 var total: int = int(ENEMIES[id]["hp"])+column*3
 # Alivio inicial apenas para elites de rotas novas; o HP de combates
 # ja salvos continua sendo recuperado diretamente do checkpoint.
 if length>4 and enemy_room(id)=="demon" and column<2:
  total -= 4-column*2
 return total

func start_battle(id: String) -> void:
 clear_ui(modal)
 clear_ui(hud)
 clear_ui(hand_ui)
 remove_actors()
 phase = "combat"
 busy = false
 atmosphere_time = 0.0
 atmosphere_refresh = 0.0
 enemy_id = id
 enemy_name = str(ENEMIES[id]["name"])
 enemy_max = encounter_health(id,stage,route_rows.size())
 enemy_hp = enemy_max
 enemy_block = 0
 boss_phase = 1
 focus_bonus = 3 if relics.has("lantern") else 0
 enemy_weak = 0
 block = (8 if relics.has("aegis") else 0) + (3 if relics.has("bracelet") else 0)
 bleed = 3 if relics.has("needle") else 0
 first_damage_used = false
 turn = 1
 energy = turn_energy()
 hand.clear()
 pending_draw_visual = 0
 discard.clear()
 draw_pile = deck.duplicate()
 shuffle_run(draw_pile)
 spawn_combat_actors()
 combat_log = "Escolha uma carta."
 intent = next_intent()
 draw_cards(6 if relics.has("tome") else 5)
 save_checkpoint()
 refresh()
 queue_redraw()

func spawn_combat_actors() -> void:
 player_actor = Actor.new()
 add_child(player_actor)
 move_child(player_actor,0)
 player_actor.position = Vector2(300,350)
 player_actor.configure(HEROES[hero_id]["actor"],false)
 if hero_id == "mage":
  player_actor.modulate = Color("c2ddff")
 elif hero_id == "renegade":
  player_actor.modulate = Color("c5b1f2")
 enemy_actor = Actor.new()
 add_child(enemy_actor)
 move_child(enemy_actor,0)
 enemy_actor.position = Vector2(970,350)
 enemy_actor.configure(str(ENEMIES[enemy_id]["actor"]),true)
 enemy_actor.modulate = Color(str(ENEMIES[enemy_id]["tint"]))
 update_boss_appearance()

# A intencao anunciada permanece fixa durante o turno do jogador.
# A segunda fase do chefe inicia no proximo turno apos atingir metade da vida.
func next_intent() -> int:
 if enemy_room(enemy_id) == "wizard" and enemy_hp * 2 <= enemy_max:
  boss_phase = 2
 var pattern: Array = ENEMIES[enemy_id]["pattern"]
 if enemy_room(enemy_id) == "wizard" and boss_phase == 2:
  pattern = ENEMIES[enemy_id]["phase2"]
 var entry: Array = pattern[(turn-1) % pattern.size()]
 intent_kind = entry[0]
 var amount: int = int(entry[1])
 # A rota antiga conserva o balanceamento anterior.
 if route_rows.size() > 4 and intent_kind in ["attack","heavy","double"]:
  amount += floori(float(stage)/3.0)
 return amount

func intent_text() -> String:
 var damage: int = maxi(0,intent-enemy_weak)
 match intent_kind:
  "guard": return "PROXIMO: ESCUDO +%d" % intent
  "heal": return "PROXIMO: CURA +%d" % intent
  "heavy": return "GOLPE PESADO: %d" % damage
  "double": return "ATAQUE DUPLO: 2 x %d" % damage
 return "PROXIMO ATAQUE: %d" % damage

func enemy_direct_damage(raw: int) -> int:
 var absorbed: int = mini(enemy_block, raw)
 enemy_block -= absorbed
 var dealt: int = mini(enemy_hp, raw - absorbed)
 enemy_hp -= dealt
 if absorbed > 0:
  status_ring(Vector2(970,350),Color("91c7ef"))
  float_feedback("%d absorvido" % absorbed,Vector2(970,235),Color("91c7ef"))
 return dealt

func update_boss_appearance() -> void:
 if enemy_room(enemy_id) == "wizard" and is_instance_valid(enemy_actor):
  var base_tint: Color = Color(str(ENEMIES[enemy_id]["tint"]))
  enemy_actor.modulate = base_tint.lerp(Color("ff7777"),0.65) if boss_phase == 2 else base_tint
  queue_redraw()

func draw_cards(count: int) -> void:
 for i in range(count):
  if hand.size() >= 7:
   break
  if draw_pile.is_empty():
   if discard.is_empty():
    break
   draw_pile = discard.duplicate()
   discard.clear()
   shuffle_run(draw_pile)
  hand.append(draw_pile.pop_back())
  pending_draw_visual += 1

func bar(parent: Node, pos: Vector2, value: int, maximum: int, color: Color) -> void:
 var base = ColorRect.new()
 base.position = pos
 base.size = Vector2(230,14)
 base.color = Color("421e29")
 base.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(base)
 var fill = ColorRect.new()
 fill.position = pos
 fill.size = Vector2(230.0 * clampf(float(value)/float(maximum),0,1),14)
 fill.color = color
 fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(fill)

func refresh() -> void:
 clear_ui(hud)
 clear_ui(hand_ui)
 label(hud,"EXPEDICAO  %d/%d" % [stage+1,route_rows.size()],Vector2(25,15),Vector2(280,34),22,GOLD)
 centered(hud,"TURNO %d" % turn,Vector2(480,15),Vector2(320,35),22,GOLD)
 relic_strip(hud,Vector2(25,52))
 var help_button: Button = button(hud,"Como jogar",Vector2(25,95),Vector2(155,44),open_guide)
 help_button.disabled = busy
 label(hud,"OURO %d" % gold,Vector2(1080,15),Vector2(180,35),22,GOLD)
 centered(hud,"%s  %d/%d" % [HEROES[hero_id]["name"],hp,max_hp],Vector2(185,366),Vector2(230,28),19)
 bar(hud,Vector2(185,397),hp,max_hp,Color("73ad83"))
 centered(hud,"Bloqueio: %d" % block,Vector2(185,414),Vector2(230,30),18,Color("a8cde3"))
 centered(hud,"%s  %d/%d" % [enemy_name,enemy_hp,enemy_max],Vector2(830,366),Vector2(280,28),19)
 bar(hud,Vector2(855,397),enemy_hp,enemy_max,Color("d47a70"))
 centered(hud,"Sangramento: %d  |  Escudo: %d" % [bleed,enemy_block],Vector2(785,414),Vector2(370,30),17,Color("e79991"))
 var intent_color: Color = Color("91c7ef") if intent_kind == "guard" else (Color("96d7a5") if intent_kind == "heal" else Color("f2a58c"))
 centered(hud,intent_text(),Vector2(755,82),Vector2(480,36),22,intent_color)
 if not busy:
  centered(hud,incoming_forecast(),Vector2(765,184),Vector2(460,32),17,Color("f2a58c"))
 if enemy_room(enemy_id) == "wizard":
  centered(hud,"FASE %d / 2" % boss_phase,Vector2(855,119),Vector2(230,30),18,GOLD)
 centered(hud,combat_log,Vector2(360,110),Vector2(560,50),20)
 centered(hud,arena_name(),Vector2(460,173),Vector2(360,26),15,GOLD)
 if not save_error.is_empty():
  centered(hud,save_error,Vector2(345,205),Vector2(590,28),15,Color("f2a58c"))
 if focus_bonus > 0:
  centered(hud,"Foco: +%d dano" % focus_bonus,Vector2(185,152),Vector2(230,30),17,GOLD)
 if enemy_weak > 0:
  centered(hud,"Fraqueza: -%d por golpe" % enemy_weak,Vector2(805,152),Vector2(330,30),17,Color("e396ac"))
 label(hud,"ENERGIA",Vector2(25,487),Vector2(140,30),20,GOLD)
 label(hud,("%d / %d" % [energy,turn_energy()]) if energy<=turn_energy() else ("%d (+%d)" % [energy,energy-turn_energy()]),Vector2(25,518),Vector2(140,55),30)
 var deck_button: Button = button(hud,"Baralho: %d" % deck.size(),Vector2(20,579),Vector2(140,38),open_inspection.bind("deck"))
 var draw_button: Button = button(hud,"Compra: %d" % draw_pile.size(),Vector2(20,623),Vector2(140,38),open_inspection.bind("draw"))
 var discard_button: Button = button(hud,"Descarte: %d" % discard.size(),Vector2(20,667),Vector2(140,38),open_inspection.bind("discard"))
 for pile_button in [deck_button,draw_button,discard_button]:
  pile_button.add_theme_font_size_override("font_size",16)
  pile_button.disabled = busy
 end_button = button(hud,"Encerrar\nturno",Vector2(1120,530),Vector2(140,82),end_turn)
 end_button.disabled = busy
 var potion_button: Button = button(hud,"Pocoes %d/%d" % [potions.size(),POTION_CAPACITY],Vector2(1120,625),Vector2(140,58),open_potion_inventory)
 potion_button.add_theme_font_size_override("font_size",16)
 potion_button.disabled = busy
 var menu_button: Button = button(hud,"Salvar e menu",Vector2(1100,135),Vector2(155,44),save_and_menu)
 menu_button.disabled = busy
 var spacing: float = minf(145.0, (924.0-132.0)/float(maxi(1,hand.size()-1)))
 var width: float = 132.0+spacing*float(maxi(0,hand.size()-1))
 var start_x: float = (1280.0-width)/2.0
 for i in range(hand.size()):
  var affordable: bool = card_data(hand[i])["cost"]<=energy and card_data(hand[i])["kind"]!="curse"
  var action: Callable = open_card_preview.bind(i) if confirm_cards else play_card.bind(i)
  var item: Button = make_card(hand_ui,hand[i],Vector2(start_x+i*spacing,477),action,busy or (not confirm_cards and not affordable),false,confirm_cards)
  if confirm_cards and not affordable:
   item.modulate = Color(0.68,0.68,0.68)
  if card_motion and not busy and i >= hand.size()-pending_draw_visual:
   var target_alpha: float = item.modulate.a
   item.modulate.a = 0.0
   item.create_tween().tween_property(item,"modulate:a",target_alpha,0.20).set_delay(float(i-maxi(0,hand.size()-pending_draw_visual))*0.045)
 if not busy:
  pending_draw_visual = 0

func make_card(parent: Node, id: String, pos: Vector2, callback: Callable, disabled: bool = false, preview_only: bool = false, allow_curse_preview: bool = false) -> Button:
 var data: Dictionary = card_data(id)
 var b = Button.new()
 b.position = pos
 b.size = Vector2(132,222)
 b.flat = true
 b.disabled = disabled or (data.kind == "curse" and not allow_curse_preview) or preview_only
 b.tooltip_text = "%s\n%s" % [data.name,data.desc] if data.kind == "curse" else "%s (%d energia)\n%s" % [data.name,data.cost,data.desc]
 if callback.is_valid() and not preview_only:
  b.pressed.connect(callback)
 parent.add_child(b)
 var tex = TextureRect.new()
 tex.texture = load("res://assets/cards/%s.png" % data.frame)
 tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
 tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 tex.stretch_mode = TextureRect.STRETCH_SCALE
 tex.size = Vector2(132,222)
 tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
 b.add_child(tex)
 var bg = ColorRect.new()
 bg.color = Color("28303d")
 bg.position = Vector2(13,39)
 bg.size = Vector2(106,88)
 bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
 b.add_child(bg)
 var art = TextureRect.new()
 var portrait_id: String = "poison" if data.kind == "curse" else str(data.get("portrait",base_card_id(id)))
 art.texture = load("res://assets/cards/portrait_" + portrait_id + ".png")
 if data.kind == "curse":
  art.modulate = Color("aa8cb8")
 art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 art.position = Vector2(9,34)
 art.size = Vector2(114,100)
 art.mouse_filter = Control.MOUSE_FILTER_IGNORE
 b.add_child(art)
 # Faixas escuras uniformizam o contraste entre as molduras originais.
 var title_band = Panel.new()
 title_band.position = Vector2(25,7)
 title_band.size = Vector2(97,30)
 title_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
 title_band.add_theme_stylebox_override("panel",style(Color("252a36"),rarity_color(id).darkened(0.35)))
 b.add_child(title_band)
 var name_label = centered(b,data.name,Vector2(27,8),Vector2(93,28),12,INK)
 name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 name_label.add_theme_constant_override("outline_size",0)
 var description_band = Panel.new()
 description_band.position = Vector2(10,132)
 description_band.size = Vector2(112,66)
 description_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
 description_band.add_theme_stylebox_override("panel",style(Color("e7dbc3"),Color("756958")))
 b.add_child(description_band)
 var desc = centered(b,data.desc,Vector2(14,134),Vector2(104,62),12,Color("20222a"))
 desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 var energy_badge = Panel.new()
 energy_badge.position = Vector2(1,2)
 energy_badge.size = Vector2(26,30)
 energy_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
 energy_badge.add_theme_stylebox_override("panel",style(Color("263c59") if data.kind!="curse" else Color("59436b"),Color("a5cae9") if data.kind!="curse" else Color("c6a0e0")))
 b.add_child(energy_badge)
 var cost = centered(b,"X" if data.kind == "curse" else str(data.cost),Vector2(1,2),Vector2(26,30),18,Color.WHITE)
 cost.add_theme_color_override("font_outline_color",Color("222b40"))
 cost.add_theme_constant_override("outline_size",6)
 var rarity_badge = Panel.new()
 rarity_badge.position = Vector2(14,199)
 rarity_badge.size = Vector2(104,18)
 rarity_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
 rarity_badge.add_theme_stylebox_override("panel",style(Color("242633"),rarity_color(id)))
 b.add_child(rarity_badge)
 centered(rarity_badge,card_rarity(id).to_upper(),Vector2.ZERO,Vector2(104,18),10,rarity_color(id))
 if disabled and not preview_only:
  b.modulate = Color(0.57,0.57,0.57)
 elif not b.disabled and OS.get_name() not in ["Android","iOS"]:
  b.mouse_entered.connect(func(): b.position.y = pos.y-8)
  b.mouse_exited.connect(func(): b.position.y = pos.y)
 return b

# Feedback visual independente dos controles reconstruidos por refresh().
func float_feedback(content: String, at: Vector2, tint: Color) -> void:
 var item: Label = centered(effects, content, at - Vector2(105, 24), Vector2(210, 48), 28, tint)
 item.add_theme_color_override("font_outline_color", Color("171923"))
 item.add_theme_constant_override("outline_size", 8)
 var motion: Tween = item.create_tween().set_parallel(true)
 motion.tween_property(item, "position", item.position - Vector2(0, 65), 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
 motion.tween_property(item, "modulate:a", 0.0, 0.35).set_delay(0.45)
 motion.chain().tween_callback(item.queue_free)

func impact(at: Vector2, tint: Color, direction: float) -> void:
 game_audio.cue("hit")
 var burst = Node2D.new()
 burst.position = at
 effects.add_child(burst)
 for i in range(9 if ambient_particles else 5):
  var ray = Line2D.new()
  var angle: float = (float(i) - 3.0) * 0.35
  var axis: Vector2 = Vector2(direction, 0).rotated(angle)
  ray.width = 3.0
  ray.default_color = tint
  ray.add_point(axis * 18.0)
  ray.add_point(axis * (32.0 + float(i % 3) * 8.0))
  burst.add_child(ray)
 # Um rastro diagonal e pequenos fragmentos distinguem impactos de auras.
 if ambient_particles:
  var slash = Line2D.new()
  slash.width = 7.0
  slash.default_color = tint.lightened(0.25)
  slash.add_point(Vector2(-34*direction,28))
  slash.add_point(Vector2(0,0))
  slash.add_point(Vector2(38*direction,-36))
  burst.add_child(slash)
  for i in range(6):
   var fragment = Polygon2D.new()
   fragment.polygon = PackedVector2Array([Vector2(0,-4),Vector2(3,0),Vector2(0,4),Vector2(-3,0)])
   fragment.color = tint
   fragment.position = Vector2(1,0).rotated(TAU*float(i)/6.0)*26.0
   burst.add_child(fragment)
 var motion: Tween = burst.create_tween().set_parallel(true)
 motion.tween_property(burst, "scale", Vector2(1.7, 1.7), 0.27).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
 motion.tween_property(burst, "modulate:a", 0.0, 0.27)
 motion.chain().tween_callback(burst.queue_free)

func status_ring(at: Vector2, tint: Color) -> void:
 var ring = Line2D.new()
 ring.position = at
 ring.width = 3.0
 ring.default_color = tint
 for i in range(33):
  var angle: float = TAU * float(i) / 32.0
  ring.add_point(Vector2(cos(angle) * 45.0, sin(angle) * 16.0))
 effects.add_child(ring)
 var motion: Tween = ring.create_tween().set_parallel(true)
 motion.tween_property(ring, "scale", Vector2(2.0, 2.0), 0.45)
 motion.tween_property(ring, "modulate:a", 0.0, 0.45)
 motion.chain().tween_callback(ring.queue_free)

func play_card(index: int) -> void:
 if busy or phase != "combat" or inspector.get_child_count()>0 or index < 0 or index >= hand.size():
  return
 var id: String = hand[index]
 var d: Dictionary = card_data(id)
 if d.kind == "curse" or d.cost > energy:
  return
 busy = true
 game_audio.cue("card")
 energy -= d.cost
 hand.remove_at(index)
 combat_log = d.name
 refresh()
 match d.kind:
  "attack", "combo", "poison", "pierce", "attack_draw", "drain", "rupture":
   player_actor.act("special" if base_card_id(id) == "heavy" or base_card_id(id) == "combo" else "attack")
   var tween = create_tween()
   tween.tween_property(player_actor,"position:x",350.0 if hero_id == "mage" else 815.0,0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
   tween.tween_property(player_actor,"position:x",300.0,0.25).set_delay(0.15)
   await get_tree().create_timer(0.22).timeout
   if d.kind == "poison":
    bleed += d.value
    float_feedback("+%d sangramento" % d.value, Vector2(970, 185), Color("e396ac"))
    impact(Vector2(970, 265), Color("e396ac"), 1.0)
   else:
    var raw_damage: int = direct_damage_value(d)
    focus_bonus = 0
    if d.kind == "rupture":
     bleed -= mini(4,bleed)
    if relics.has("fang") and not first_damage_used:
     first_damage_used = true
    var dealt: int
    if d.kind == "pierce":
     dealt = mini(enemy_hp,raw_damage)
     enemy_hp -= dealt
    else:
     dealt = enemy_direct_damage(raw_damage)
    float_feedback("-%d" % dealt, Vector2(970, 185), Color("ffbd9c"))
    impact(Vector2(970, 265), Color("f6d298"), 1.0)
    if d.kind == "drain":
     var healed: int = mini(max_hp-hp,floori(float(dealt)/2.0))
     hp += healed
     if healed > 0:
      status_ring(Vector2(300,350),Color("96d7a5"))
      float_feedback("+%d vida" % healed,Vector2(300,185),Color("96d7a5"))
    if d.kind == "combo":
     block += d.value
     status_ring(Vector2(300, 350), Color("91c7ef"))
     float_feedback("+%d bloqueio" % d.value, Vector2(300, 185), Color("91c7ef"))
    if d.kind == "attack_draw" and enemy_hp > 0:
     draw_cards(1)
   if enemy_hp > 0 and d.kind != "poison":
    enemy_actor.act("hurt")
   refresh()
   await tween.finished
  "block", "block_draw", "blood_guard":
   game_audio.cue("guard")
   block += d.value
   if d.kind == "blood_guard":
    bleed += 2
    float_feedback("+2 sangramento",Vector2(970,185),Color("e396ac"))
   if d.kind == "block_draw":
    draw_cards(1)
   status_ring(Vector2(300, 350), Color("91c7ef"))
   float_feedback("+%d bloqueio" % d.value, Vector2(300, 185), Color("91c7ef"))
  "focus":
   focus_bonus += int(d.value)
   float_feedback("+%d foco" % d.value,Vector2(300,185),GOLD)
  "weak":
   enemy_weak += int(d.value)
   float_feedback("+%d fraqueza" % d.value,Vector2(970,185),Color("e396ac"))
  "heal":
   var previous_hp: int = hp
   hp = mini(max_hp,hp+d.value)
   status_ring(Vector2(300, 350), Color("96d7a5"))
   float_feedback("+%d vida" % (hp-previous_hp), Vector2(300, 185), Color("96d7a5"))
  "draw":
   var previous_hand: int = hand.size()
   draw_cards(d.value)
   float_feedback("+%d cartas" % (hand.size()-previous_hand), Vector2(300, 185), GOLD)
 discard.append(id)
 if enemy_hp <= 0:
  await win_battle()
  return
 busy = false
 save_checkpoint()
 refresh()

func end_turn() -> void:
 if busy or phase != "combat" or inspector.get_child_count()>0:
  return
 busy = true
 animate_discard(hand.size())
 discard.append_array(hand)
 hand.clear()
 pending_draw_visual = 0
 combat_log = "Turno do inimigo"
 refresh()
 if bleed > 0:
  var bleed_damage: int = mini(enemy_hp, bleed)
  enemy_hp = maxi(0,enemy_hp-bleed)
  bleed -= 1
  float_feedback("-%d sangramento" % bleed_damage, Vector2(970, 185), Color("e396ac"))
  impact(Vector2(970, 265), Color("e396ac"), 1.0)
  refresh()
  if enemy_hp <= 0:
   await win_battle()
   return
  enemy_actor.act("hurt")
  await get_tree().create_timer(0.35).timeout
 # O escudo dura ate o fim do turno do jogador; sangramento ignora escudo.
 enemy_block = 0
 if intent_kind == "guard" or intent_kind == "heal":
  enemy_actor.act("special")
  await get_tree().create_timer(0.24).timeout
  if intent_kind == "guard":
   enemy_block = intent
   combat_log = "O inimigo ganhou %d de escudo." % intent
   status_ring(Vector2(970,350),Color("91c7ef"))
   float_feedback("+%d escudo" % intent,Vector2(970,185),Color("91c7ef"))
  else:
   var healed: int = mini(intent,enemy_max-enemy_hp)
   enemy_hp += healed
   combat_log = "O inimigo recuperou %d HP." % healed
   status_ring(Vector2(970,350),Color("96d7a5"))
   float_feedback("+%d vida" % healed,Vector2(970,185),Color("96d7a5"))
  block = 0
  refresh()
  await get_tree().create_timer(0.35).timeout
 else:
  enemy_actor.act("special" if intent_kind == "heavy" or intent_kind == "double" else "attack")
  var tween: Tween = create_tween()
  tween.tween_property(enemy_actor,"position:x",925.0 if ENEMIES[enemy_id]["actor"] == "wizard" else 455.0,0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
  tween.tween_property(enemy_actor,"position:x",970.0,0.27).set_delay(0.17)
  await get_tree().create_timer(0.24).timeout
  var hits: int = 2 if intent_kind == "double" else 1
  var effective_hit: int = maxi(0,intent-enemy_weak)
  enemy_weak = 0
  var absorbed: int = 0
  var damage: int = 0
  for hit in range(hits):
   if hp <= 0:
    break
   var blocked: int = mini(block,effective_hit)
   block -= blocked
   absorbed += blocked
   var dealt: int = mini(hp,maxi(0,effective_hit-blocked))
   hp -= dealt
   damage += dealt
  if hp == 0:
   record_expedition(false)
   clear_checkpoint()
  block = 0
  combat_log = "Voce recebeu %d de dano." % damage
  if absorbed > 0:
   status_ring(Vector2(300,350),Color("91c7ef"))
   float_feedback("%d absorvido" % absorbed,Vector2(300,235),Color("91c7ef"))
  if damage > 0:
   impact(Vector2(300,265),Color("ffbd9c"),-1.0)
   float_feedback("-%d" % damage,Vector2(300,185),Color("ffbd9c"))
   if hp > 0:
    player_actor.act("hurt")
  else:
   combat_log = "Ataque bloqueado!"
  refresh()
  await tween.finished
 if hp <= 0:
  player_actor.act("death")
  await get_tree().create_timer(0.7).timeout
  finish_run(false)
  return
 turn += 1
 energy = turn_energy()
 if relics.has("bracelet"):
  block += 3
 var previous_phase: int = boss_phase
 intent = next_intent()
 if boss_phase != previous_phase:
  combat_log = "O chefe entrou na segunda fase!"
  update_boss_appearance()
  status_ring(Vector2(970,350),Color("f2a58c"))
 draw_cards(5)
 busy = false
 save_checkpoint()
 refresh()

func win_battle() -> void:
 game_audio.cue("victory")
 enemy_actor.act("death")
 combat_log = "Vitoria!"
 refresh()
 await get_tree().create_timer(0.75).timeout
 gold += int(ENEMIES[enemy_id]["gold"]) + (5 if relics.has("coin") else 0)
 if route_rows.size() > 4:
  gold += stage*2
 if relics.has("heart"):
  hp = mini(max_hp,hp+5)
 # A nova reliquia passa a valer nos proximos combates, nao retroativamente.
 reward_relic = grant_elite_relic() if enemy_room(enemy_id) == "demon" else ""
 stage += 1
 if stage >= route_rows.size():
  finish_run(true)
  return
 reward_potion = ""
 if potions.size() < POTION_CAPACITY and (enemy_room(enemy_id) == "demon" or rng.randi_range(1,100) <= 40):
  reward_potion = random_potion()
  potions.append(reward_potion)
 var options: Array = Cards.rewards_for(hero_id)
 shuffle_run(options)
 reward_options = options.slice(0,3)
 show_reward()

func show_reward() -> void:
 phase = "reward"
 busy = false
 save_checkpoint()
 clear_ui(hand_ui)
 clear_ui(hud)
 remove_actors()
 panel("Vitoria!", "%d/%d etapas  |  %d ouro  |  %d/%d vida" % [stage,route_rows.size(),gold,hp,max_hp])
 centered(modal,"Escolha uma carta para adicionar ao baralho",Vector2(100,202),Vector2(1080,26),18,INK)
 if not reward_relic.is_empty():
  centered(modal,"Reliquia: " + str(RELICS[reward_relic]["name"]),Vector2(100,230),Vector2(1080,24),19,GOLD)
  centered(modal,RELICS[reward_relic]["desc"],Vector2(100,255),Vector2(1080,22),15)
 for i in range(reward_options.size()):
  var id: String = reward_options[i]
  var x: float = 410.0+i*230.0
  var slot = Panel.new()
  slot.position = Vector2(x-91,280)
  slot.size = Vector2(182,298)
  slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
  slot.add_theme_stylebox_override("panel",style(Color("222935"),rarity_color(id).darkened(0.45)))
  modal.add_child(slot)
  var reward_card: Button = make_card(modal,id,Vector2(x-79.2,287),take_reward.bind(id))
  reward_card.scale = Vector2(1.2,1.2)
  centered(modal,"%d no baralho" % deck.count(id),Vector2(x-85,555),Vector2(170,22),14,INK)
 if not reward_potion.is_empty():
  centered(modal,"Pocao obtida: " + str(POTIONS[reward_potion]["name"]),Vector2(100,580),Vector2(1080,30),19,Color(POTIONS[reward_potion]["color"]))
 button(modal,"Pular recompensa",Vector2(145,630),Vector2(300,55),skip_reward)
 button(modal,"Salvar e menu",Vector2(490,630),Vector2(300,55),save_and_menu)
 button(modal,"Ver baralho",Vector2(835,630),Vector2(300,55),open_inspection.bind("deck"))
 show_save_warning(modal,Vector2(100,691))

func skip_reward() -> void:
 if phase == "reward" and inspector.get_child_count()==0:
  reward_options.clear()
  reward_relic = ""
  reward_potion = ""
  show_route()

func take_reward(id: String) -> void:
 if phase != "reward" or inspector.get_child_count()>0 or not reward_options.has(id):
  return
 deck.append(id)
 skip_reward()

func record_expedition(won: bool) -> void:
 if run_result.is_empty():
  run_result = progress.record_result(run_id,hero_id,stage,route_rows.size(),won,gold,relics.size())

func finish_run(won: bool) -> void:
 if phase == "finished":
  return
 record_expedition(won)
 clear_checkpoint()
 phase = "finished"
 if not won:
  game_audio.cue("defeat")
 clear_ui(hud)
 clear_ui(hand_ui)
 remove_actors()
 panel("Expedicao concluida!" if won else "Voce foi derrotado", "Ouro: %d  |  Cartas: %d  |  Etapas: %d/%d" % [gold,deck.size(),stage,route_rows.size()])
 relic_strip(modal, Vector2(100,260))
 var summary: String = "Perfil nao salvo: " + progress.error_message if run_result.is_empty() else "+%d XP | Nivel %d" % [run_result.xp,progress.level()]
 centered(modal,summary,Vector2(100,302),Vector2(1080,32),22,GOLD)
 if run_result.is_empty():
  button(modal,"Tentar salvar perfil",Vector2(845,355),Vector2(335,65),retry_profile_result.bind(won))
 if won and enemy_room(enemy_id) == "wizard":
  centered(modal,str(ENEMIES[enemy_id]["ending"]),Vector2(100,215),Vector2(1080,36),21,GOLD)
 button(modal,"Nova expedicao",Vector2(460,355),Vector2(360,65),show_hero_selection)
 button(modal,"Menu",Vector2(460,440),Vector2(360,65),show_menu)
 button(modal,"Historico e desbloqueios",Vector2(460,525),Vector2(360,60),open_progress.bind("menu"))
 queue_redraw()


# Salvamento binario de variantes, sem instanciacao de objetos.
# Somente estados estaveis sao escritos; animacoes interrompidas voltam
# ao ultimo comando completo. O RNG acompanha o estado da expedicao.
func shuffle_run(items: Array) -> void:
 for i in range(items.size()-1,0,-1):
  var j: int = rng.randi_range(0,i)
  var temporary: Variant = items[i]
  items[i] = items[j]
  items[j] = temporary

func show_save_warning(parent: Node, at: Vector2) -> void:
 if not save_error.is_empty():
  centered(parent,save_error,at,Vector2(1080,26),15,Color("f2a58c"))

func save_checkpoint() -> bool:
 if phase not in ["route","shop","event","event_result","reward","combat"]:
  return false
 if phase == "combat" and busy:
  return false
 var snapshot: Dictionary = {
  "version":SAVE_VERSION, "phase":phase, "hero":hero_id, "run_id":run_id,
  "hp":hp, "max_hp":max_hp, "gold":gold, "stage":stage,
  "deck":deck, "relics":relics, "route_rows":route_rows,
  "route_history":route_history, "shop_stage":shop_stage,
  "shop_stock":shop_stock, "shop_removed":shop_removed,
  "shop_upgraded":shop_upgraded, "shop_message":shop_message,
  "active_event":active_event, "event_outcome":event_outcome,
  "reward_options":reward_options, "reward_relic":reward_relic,
  "potions":potions, "shop_potion":shop_potion, "reward_potion":reward_potion,
  "rng_seed":rng.seed, "rng_state":rng.state, "enemy_id":enemy_id, "enemy_hp":enemy_hp,
  "enemy_max":enemy_max, "turn":turn, "energy":energy, "block":block,
  "bleed":bleed, "first_damage_used":first_damage_used, "intent":intent,
  "intent_kind":intent_kind, "enemy_block":enemy_block, "boss_phase":boss_phase,
  "focus_bonus":focus_bonus, "enemy_weak":enemy_weak,
  "hand":hand, "draw_pile":draw_pile, "discard":discard, "combat_log":combat_log
 }
 if not valid_checkpoint(snapshot):
  save_error = "Estado invalido. Salvamento anterior preservado."
  push_warning(save_error)
  return false
 var file: FileAccess = FileAccess.open(SAVE_TEMP, FileAccess.WRITE)
 if file == null:
  save_error = "Nao foi possivel salvar a expedicao."
  push_warning(save_error)
  return false
 file.store_var(snapshot, false)
 file.flush()
 var status_code: Error = file.get_error()
 file.close()
 if status_code != OK:
  save_error = "Falha ao gravar o salvamento. O anterior foi preservado."
  push_warning(save_error)
  return false
 # Nao conserva uma partida diferente como alternativa de recuperacao.
 var previous: Dictionary = read_checkpoint_file(SAVE_PATH)
 if not previous.is_empty() and previous.run_id == run_id:
  if not copy_checkpoint_backup():
   save_error = "Falha ao preparar copia de seguranca. Salvamento anterior preservado."
   push_warning(save_error)
   return false
 elif FileAccess.file_exists(SAVE_BACKUP):
  var backup: Dictionary = read_checkpoint_file(SAVE_BACKUP)
  if backup.is_empty() or backup.run_id != run_id:
   if DirAccess.remove_absolute(SAVE_BACKUP) != OK:
    save_error = "Falha ao remover copia de outra expedicao."
    push_warning(save_error)
    return false
 if DirAccess.rename_absolute(SAVE_TEMP, SAVE_PATH) != OK:
  save_error = "Falha ao gravar o salvamento. O anterior foi preservado."
  push_warning(save_error)
  return false
 save_error = ""
 recovered_checkpoint = false
 return true

func copy_checkpoint_backup() -> bool:
 if DirAccess.copy_absolute(SAVE_PATH,SAVE_BACKUP_TEMP) != OK:
  return false
 if DirAccess.rename_absolute(SAVE_BACKUP_TEMP,SAVE_BACKUP) != OK:
  return false
 return true

func clear_checkpoint() -> void:
 recovered_checkpoint = false
 # Remove a copia primeiro para evitar retomar uma partida encerrada.
 for path in [SAVE_BACKUP,SAVE_BACKUP_TEMP,SAVE_TEMP,SAVE_PATH]:
  if FileAccess.file_exists(path):
   if DirAccess.remove_absolute(path) != OK:
    push_warning("Falha ao remover salvamento: " + path)

func valid_card_list(items: Variant) -> bool:
 if not items is Array:
  return false
 for id in items:
  if not id is String:
   return false
  if id != "curse" and not Cards.DATA.has(base_card_id(id)):
   return false
 return true

func valid_checkpoint(d: Dictionary) -> bool:
 if d.get("version",-1) != SAVE_VERSION:
  return false
 var keys: Array = ["phase","hero","run_id","hp","max_hp","gold","stage","deck","relics","route_rows","route_history","shop_stage","shop_stock","shop_removed","shop_upgraded","shop_message","active_event","event_outcome","reward_options","reward_relic","potions","shop_potion","reward_potion","rng_seed","rng_state","enemy_id","enemy_hp","enemy_max","turn","energy","block","bleed","first_damage_used","intent","intent_kind","enemy_block","boss_phase","focus_bonus","enemy_weak","hand","draw_pile","discard","combat_log"]
 for key in keys:
  if not d.has(key):
   return false
 for key in ["phase","hero","run_id","shop_message","active_event","event_outcome","reward_relic","enemy_id","combat_log","intent_kind","shop_potion","reward_potion"]:
  if not d[key] is String:
   return false
 for key in ["hp","max_hp","gold","stage","shop_stage","rng_seed","rng_state","enemy_hp","enemy_max","turn","energy","block","bleed","intent","enemy_block","boss_phase","focus_bonus","enemy_weak"]:
  if not d[key] is int:
   return false
 for key in ["shop_removed","shop_upgraded","first_damage_used"]:
  if not d[key] is bool:
   return false
 if d.run_id.is_empty() or d.run_id.length()>128:
  return false
 if not HEROES.has(d.hero) or d.phase not in ["route","shop","event","event_result","reward","combat"]:
  return false
 if d.stage < 0 or d.stage >= NEW_ROUTE_LENGTH or d.max_hp != HEROES[d.hero]["hp"] or d.hp <= 0 or d.hp > d.max_hp or d.gold < 0:
  return false
 if not d.potions is Array or d.potions.size() > POTION_CAPACITY:
  return false
 for id in d.potions:
  if not id is String or not POTIONS.has(id):
   return false
 if d.shop_potion != "" and not POTIONS.has(d.shop_potion):
  return false
 if d.reward_potion != "" and not POTIONS.has(d.reward_potion):
  return false
 if not valid_card_list(d.deck) or d.deck.size() < MIN_DECK_SIZE:
  return false
 if not d.relics is Array or not d.route_rows is Array or not d.route_history is Array or not d.shop_stock is Array or not d.reward_options is Array:
  return false
 var seen: Array = []
 for id in d.relics:
  if not id is String or not RELICS.has(id) or seen.has(id):
   return false
  seen.append(id)
 var total: int = d.route_rows.size()
 if total not in [4,NEW_ROUTE_LENGTH] or d.stage >= total:
  return false
 var event_count: int = 0
 for col in range(total):
  var row: Variant = d.route_rows[col]
  if not row is Array or row.size() != (1 if col == total-1 else 3):
   return false
  if col == total-1:
   if row[0] != "wizard":
    return false
  else:
   if row.count("blood") != 1 or row.count("demon") != 1 or row.count("rest") + row.count("event") != 1:
    return false
   event_count += row.count("event")
 if event_count != (1 if total == 4 else 2) or d.route_rows[0].has("event"):
  return false
 if total == NEW_ROUTE_LENGTH:
  if int(d.route_rows[1].has("event")) + int(d.route_rows[2].has("event")) != 1:
   return false
  if int(d.route_rows[3].has("event")) + int(d.route_rows[4].has("event")) != 1:
   return false
 var pending: bool = d.phase == "combat" or d.phase == "event"
 if d.route_history.size() != d.stage + (1 if pending else 0):
  return false
 for i in range(d.route_history.size()):
  var lane: Variant = d.route_history[i]
  if not lane is int or lane < 0 or lane >= d.route_rows[i].size():
   return false
  if i > 0 and not route_connected(i-1,d.route_history[i-1],lane,total):
   return false
 if d.shop_stage < -1 or d.shop_stage > d.stage:
  return false
 if d.shop_stock.size() != (0 if d.shop_stage == -1 else 3):
  return false
 var stock_seen: Array = []
 for id in d.shop_stock:
  if not id is String or (id != "" and (not Cards.rewards_for(d.hero).has(id) or stock_seen.has(id))):
   return false
  if id != "":
   stock_seen.append(id)
 if d.phase == "shop" and (d.stage < 1 or d.shop_stage != d.stage):
  return false
 if d.phase == "event":
  if not EVENTS.has(d.active_event) or d.route_rows[d.stage][d.route_history[d.stage]] != "event":
   return false
 if d.phase == "event_result":
  if d.stage < 1 or d.event_outcome.is_empty() or d.route_rows[d.stage-1][d.route_history[d.stage-1]] != "event":
   return false
 if d.phase == "reward":
  if d.stage < 1 or d.reward_options.size() != 3:
   return false
  if d.route_rows[d.stage-1][d.route_history[d.stage-1]] not in ["blood","demon"]:
   return false
  var reward_seen: Array = []
  for id in d.reward_options:
   if not id is String or not Cards.rewards_for(d.hero).has(id) or reward_seen.has(id):
    return false
   reward_seen.append(id)
  if d.reward_relic != "" and not d.relics.has(d.reward_relic):
   return false
 if d.focus_bonus < 0 or d.enemy_weak < 0:
  return false
 if d.phase == "combat":
  if d.intent_kind not in ["attack","heavy","double","guard","heal"] or d.enemy_block < 0 or d.boss_phase not in [1,2]:
   return false
  if enemy_room(d.enemy_id) != "wizard" and d.boss_phase != 1:
   return false
  if not ENEMIES.has(d.enemy_id) or d.route_rows[d.stage][d.route_history[d.stage]] != enemy_room(d.enemy_id):
   return false
  if d.enemy_hp <= 0 or d.enemy_hp > d.enemy_max or d.turn < 1 or d.energy < 0 or d.energy > MAX_COMBAT_ENERGY or d.block < 0 or d.bleed < 0 or d.intent < 0:
   return false
  if not valid_card_list(d.hand) or not valid_card_list(d.draw_pile) or not valid_card_list(d.discard) or d.hand.size() > 7:
   return false
  var combined: Array = d.hand + d.draw_pile + d.discard
  var expected: Array = d.deck.duplicate()
  combined.sort()
  expected.sort()
  if combined != expected:
   return false
 return true

func read_checkpoint_file(path: String) -> Dictionary:
 if not FileAccess.file_exists(path):
  return {}
 var file: FileAccess = FileAccess.open(path, FileAccess.READ)
 if file == null:
  return {}
 if file.get_length() > 1048576:
  file.close()
  return {}
 var raw: Variant = file.get_var(false)
 file.close()
 if raw is Dictionary and raw.get("version",-1) == 1:
  # Mantem o ataque previamente anunciado no checkpoint antigo.
  raw["version"] = 2
  raw["intent_kind"] = "attack"
  raw["enemy_block"] = 0
  raw["boss_phase"] = 1
 if raw is Dictionary and raw.get("version",-1) == 2:
  raw["version"] = 3
  raw["focus_bonus"] = 0
  raw["enemy_weak"] = 0
 if raw is Dictionary and raw.get("version",-1) == 3:
  raw["version"] = 4
  raw["potions"] = []
  raw["shop_potion"] = ""
  raw["reward_potion"] = ""
 if raw is Dictionary and raw.get("version",-1) == 4:
  raw["version"] = SAVE_VERSION
  raw["run_id"] = "legacy:" + str(raw.get("rng_seed",0))
 if not raw is Dictionary or not valid_checkpoint(raw):
  return {}
 return raw

func read_checkpoint() -> Dictionary:
 recovered_checkpoint = false
 save_error = ""
 var raw: Dictionary = read_checkpoint_file(SAVE_PATH)
 # Um checkpoint ausente nao significa que uma partida precisa ser restaurada:
 # a recuperacao e reservada ao arquivo principal existente, mas ilegivel.
 if raw.is_empty() and FileAccess.file_exists(SAVE_PATH):
  raw = read_checkpoint_file(SAVE_BACKUP)
  if not raw.is_empty():
   recovered_checkpoint = true
   save_error = "Salvamento principal invalido. Copia anterior disponivel."
  else:
   save_error = "Salvamento invalido ou incompativel."
 if raw.is_empty():
  return {}
 if not progress.find_result(raw.run_id).is_empty():
  clear_checkpoint()
  save_error = ""
  return {}
 return raw

func save_and_menu() -> void:
 if inspector.get_child_count()>0:
  return
 if busy and phase == "combat":
  return
 if save_checkpoint():
  show_menu()
 else:
  float_feedback("Falha ao salvar",Vector2(640,85),Color("f2a58c"))

func resume_run() -> void:
 if phase != "menu":
  return
 var d: Dictionary = read_checkpoint()
 if d.is_empty():
  show_menu()
  return
 hero_id = d.hero
 run_id = d.run_id
 run_result = {}
 enemy_id = d.enemy_id if ENEMIES.has(d.enemy_id) else ""
 hp = d.hp
 max_hp = d.max_hp
 gold = d.gold
 stage = d.stage
 deck = d.deck.duplicate()
 relics.assign(d.relics)
 route_rows = d.route_rows.duplicate(true)
 route_history.assign(d.route_history)
 shop_stage = d.shop_stage
 shop_stock = d.shop_stock.duplicate()
 shop_removed = d.shop_removed
 shop_upgraded = d.shop_upgraded
 shop_message = d.shop_message
 active_event = d.active_event
 event_outcome = d.event_outcome
 reward_options = d.reward_options.duplicate()
 reward_relic = d.reward_relic
 potions.assign(d.potions)
 shop_potion = d.shop_potion
 reward_potion = d.reward_potion
 rng.seed = d.rng_seed
 rng.state = d.rng_state
 busy = false
 match d.phase:
  "route":
   show_route()
  "shop":
   show_shop()
  "event":
   show_event()
  "event_result":
   show_event_result()
  "reward":
   show_reward()
  "combat":
   phase = "combat"
   clear_ui(modal)
   clear_ui(hud)
   clear_ui(hand_ui)
   remove_actors()
   enemy_id = d.enemy_id
   enemy_name = str(ENEMIES[enemy_id]["name"])
   enemy_hp = d.enemy_hp
   enemy_max = d.enemy_max
   turn = d.turn
   energy = d.energy
   block = d.block
   bleed = d.bleed
   first_damage_used = d.first_damage_used
   intent = d.intent
   intent_kind = d.intent_kind
   enemy_block = d.enemy_block
   boss_phase = d.boss_phase
   focus_bonus = d.focus_bonus
   enemy_weak = d.enemy_weak
   hand = d.hand.duplicate()
   pending_draw_visual = 0
   draw_pile = d.draw_pile.duplicate()
   discard = d.discard.duplicate()
   combat_log = d.combat_log
   spawn_combat_actors()
   if recovered_checkpoint:
    save_checkpoint()
   refresh()
   queue_redraw()


# Consulta somente leitura. A pilha de compra e ordenada por ID, nunca
# pela ordem real de compra. Nenhum estado de jogo ou RNG e modificado.
func open_inspection(source: String) -> void:
 if inspector.get_child_count()>0:
  return
 if busy and phase == "combat":
  return
 if phase not in ["route","combat","shop","reward"]:
  return
 if source not in ["deck","draw","discard"]:
  return
 if source != "deck" and phase != "combat":
  return
 inspection_source = source
 inspection_filter = "all"
 inspection_page = 0
 hud.hide()
 hand_ui.hide()
 modal.hide()
 show_inspection()

func close_inspection() -> void:
 preview_index = -1
 preview_card_id = ""
 clear_ui(inspector)
 hud.show()
 hand_ui.show()
 modal.show()

func filter_inspection(next_filter: String) -> void:
 inspection_filter = next_filter
 inspection_page = 0
 show_inspection()

func change_inspection_page(direction: int) -> void:
 inspection_page = maxi(0,inspection_page+direction)
 show_inspection()

func show_inspection() -> void:
 clear_ui(inspector)
 var cover = ColorRect.new()
 cover.size = Vector2(1280,720)
 cover.color = Color(0.035,0.045,0.07,0.98)
 cover.mouse_filter = Control.MOUSE_FILTER_STOP
 inspector.add_child(cover)
 var items: Array = deck if inspection_source == "deck" else (draw_pile if inspection_source == "draw" else discard)
 var titles: Dictionary = {"deck":"Baralho completo","draw":"Pilha de compra (sem ordem)","discard":"Pilha de descarte"}
 centered(cover,titles[inspection_source],Vector2(100,35),Vector2(1080,50),34,GOLD)
 centered(cover,"%d cartas  |  Consulta sem alterar a partida" % items.size(),Vector2(100,90),Vector2(1080,30),19)
 var filters: Array = [["all","Todas"],["Comum","Comuns"],["Incomum","Incomuns"],["Rara","Raras"],["Maldicao","Maldicoes"]]
 for i in range(filters.size()):
  var f: Array = filters[i]
  var tab: Button = button(cover,f[1],Vector2(180+i*185,132),Vector2(175,44),filter_inspection.bind(f[0]))
  tab.disabled = inspection_filter == f[0]
 var counts: Dictionary = {}
 for id in items:
  if inspection_filter != "all" and card_rarity(id) != inspection_filter:
   continue
  counts[id] = int(counts.get(id,0))+1
 var ids: Array = counts.keys()
 ids.sort()
 var pages: int = maxi(1,ceili(float(ids.size())/10.0))
 inspection_page = clampi(inspection_page,0,pages-1)
 var first: int = inspection_page*10
 if ids.is_empty():
  centered(cover,"Nenhuma carta nesta categoria.",Vector2(100,290),Vector2(1080,60),24)
 for i in range(first,mini(ids.size(),first+10)):
  var slot: int = i-first
  var id: String = ids[i]
  var card_position: Vector2 = Vector2(217+(slot%5)*178,188+floori(float(slot)/5.0)*226)
  var item: Button = make_card(cover,id,card_position,Callable(),false,true)
  item.scale = Vector2(0.91,0.91)
  centered(cover,"x%d" % counts[id],card_position+Vector2(122,80),Vector2(48,32),19,GOLD)
 var previous: Button = button(cover,"Anterior",Vector2(190,646),Vector2(190,48),change_inspection_page.bind(-1))
 previous.disabled = inspection_page == 0
 var following: Button = button(cover,"Proxima",Vector2(900,646),Vector2(190,48),change_inspection_page.bind(1))
 following.disabled = inspection_page >= pages-1
 centered(cover,"%d / %d" % [inspection_page+1,pages],Vector2(400,646),Vector2(150,48),19)
 var close_button: Button = button(cover,"Fechar",Vector2(560,646),Vector2(250,48),close_inspection)
 close_button.grab_focus()

# Cartas viradas voam ate a pilha de descarte; nao participam da logica.
func animate_discard(count: int) -> void:
 if count <= 0 or not card_motion:
  return
 var spacing: float = minf(145.0,(924.0-132.0)/float(maxi(1,count-1)))
 var start_x: float = (1280.0-(132.0+spacing*float(maxi(0,count-1))))/2.0
 for i in range(count):
  var back = Panel.new()
  back.position = Vector2(start_x+spacing*i,477)
  back.size = Vector2(132,222)
  back.mouse_filter = Control.MOUSE_FILTER_IGNORE
  back.add_theme_stylebox_override("panel",style(Color("30394b"),GOLD))
  effects.add_child(back)
  centered(back,"CARD\nROGUE",Vector2(8,60),Vector2(116,102),18,GOLD)
  var flight: Tween = back.create_tween().set_parallel(true)
  var delay: float = float(i)*0.035
  flight.tween_property(back,"position",Vector2(78,681),0.28).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
  flight.tween_property(back,"scale",Vector2(0.13,0.13),0.28).set_delay(delay)
  flight.tween_property(back,"modulate:a",0.0,0.14).set_delay(delay+0.14)
  flight.chain().tween_callback(back.queue_free)


# Consumiveis: somente durante o turno do jogador, sem custo de energia.
func random_potion() -> String:
 var ids: Array = POTIONS.keys()
 return ids[rng.randi_range(0,ids.size()-1)]

func buy_shop_potion() -> void:
 if phase != "shop" or shop_stage != stage or inspector.get_child_count()>0:
  return
 if not POTIONS.has(shop_potion) or gold < POTION_PRICE or potions.size() >= POTION_CAPACITY:
  return
 gold -= POTION_PRICE
 potions.append(shop_potion)
 shop_message = "Comprou pocao de " + str(POTIONS[shop_potion]["name"]) + "."
 shop_potion = ""
 show_shop()

func can_use_potion(id: String) -> bool:
 if phase != "combat" or busy or not POTIONS.has(id):
  return false
 if id == "heal":
  return hp < max_hp
 if id == "energy":
  return energy < MAX_COMBAT_ENERGY
 return true

func open_potion_inventory() -> void:
 if phase not in ["route","shop","combat"] or (phase == "combat" and busy):
  return
 if inspector.get_child_count()>0:
  return
 clear_ui(inspector)
 hud.hide()
 hand_ui.hide()
 modal.hide()
 var cover = ColorRect.new()
 cover.name = "PotionInventory"
 cover.size = Vector2(1280,720)
 cover.color = Color(0.035,0.045,0.07,0.98)
 cover.mouse_filter = Control.MOUSE_FILTER_STOP
 inspector.add_child(cover)
 centered(cover,"Bolsa de pocoes",Vector2(100,45),Vector2(1080,60),36,GOLD)
 centered(cover,"%d / %d espacos | Uso apenas durante o combate" % [potions.size(),POTION_CAPACITY],Vector2(100,115),Vector2(1080,40),20)
 for i in range(POTION_CAPACITY):
  var x: float = 145.0+float(i)*340.0
  var slot = Panel.new()
  slot.position = Vector2(x,190)
  slot.size = Vector2(310,330)
  slot.add_theme_stylebox_override("panel",style(Color("242b38"),Color("716046")))
  cover.add_child(slot)
  if i >= potions.size():
   centered(slot,"Espaco vazio",Vector2(15,120),Vector2(280,65),22)
   continue
  var id: String = potions[i]
  var data: Dictionary = POTIONS[id]
  var tint: Color = Color(data["color"])
  add_potion_bottle(slot,id,Vector2(115,48),tint)
  centered(slot,data["name"],Vector2(15,12),Vector2(280,36),24,tint)
  var description: Label = centered(slot,data["desc"],Vector2(15,166),Vector2(280,70),19)
  description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
  var use_button: Button = button(slot,"Usar pocao" if can_use_potion(id) else potion_status(id),Vector2(22,250),Vector2(266,56),use_potion.bind(i))
  use_button.add_theme_font_size_override("font_size",17)
  use_button.disabled = not can_use_potion(id)
 var close_button: Button = button(cover,"Voltar",Vector2(490,610),Vector2(300,60),close_inspection)
 close_button.grab_focus()

func use_potion(index: int) -> void:
 if phase != "combat" or busy or inspector.get_child_count() == 0 or inspector.get_child(0).name != "PotionInventory":
  return
 if index < 0 or index >= potions.size():
  return
 var id: String = potions[index]
 if not can_use_potion(id):
  return
 var data: Dictionary = POTIONS[id]
 var amount: int = int(data["value"])
 # Consome exatamente uma unidade, antes do efeito e do checkpoint.
 potions.remove_at(index)
 var feedback: String = ""
 match id:
  "heal":
   var healed: int = mini(amount,max_hp-hp)
   hp += healed
   feedback = "+%d vida" % healed
  "energy":
   var gained: int = mini(amount,MAX_COMBAT_ENERGY-energy)
   energy += gained
   feedback = "+%d energia" % gained
  "guard":
   block += amount
   feedback = "+%d bloqueio" % amount
  "power":
   focus_bonus += amount
   feedback = "+%d foco" % amount
 combat_log = "Pocao de " + str(data["name"])
 game_audio.cue("potion")
 close_inspection()
 status_ring(Vector2(300,350),Color(data["color"]))
 float_feedback(feedback,Vector2(300,185),Color(data["color"]))
 save_checkpoint()
 refresh()


# Perfil e historico sao independentes da expedicao em andamento.
func open_progress(destination: String) -> void:
 if phase not in ["menu","hero_selection","finished"]:
  return
 progress_return = destination
 history_page = 0
 show_progress()

func leave_progress() -> void:
 if progress_return == "hero_selection":
  show_hero_selection()
 else:
  show_menu()

func change_history_page(direction: int) -> void:
 history_page += direction
 show_progress()

func show_progress() -> void:
 phase = "profile"
 panel("Perfil do aventureiro","Nivel %d  |  %d XP acumulados" % [progress.level(),progress.data.xp])
 var summary: String = "%d vitorias   |   %d derrotas   |   Melhor etapa: %d" % [progress.data.wins,progress.data.losses,progress.data.best_stage]
 centered(modal,summary,Vector2(100,215),Vector2(1080,35),22,GOLD)
 centered(modal,"DESBLOQUEIOS",Vector2(75,266),Vector2(425,36),22,GOLD)
 var unlocked: Array[String] = progress.unlocked_potions()
 var ids: Array[String] = ["heal","guard","energy","power"]
 for i in range(ids.size()):
  var id: String = ids[i]
  var caption_text: String = "%s  |  %s" % [POTIONS[id]["name"],"Liberada" if unlocked.has(id) else "%d XP" % Progress.UNLOCKS[id]]
  centered(modal,caption_text,Vector2(75,315+i*47),Vector2(425,42),20,Color(POTIONS[id]["color"]) if unlocked.has(id) else Color("9da4b1"))
 centered(modal,"Escolha uma pocao inicial ao iniciar outra expedicao.",Vector2(75,510),Vector2(425,40),15)
 centered(modal,"ULTIMAS EXPEDICOES",Vector2(530,266),Vector2(675,36),22,GOLD)
 var entries: Array = progress.data.history
 var pages: int = maxi(1,ceili(float(entries.size())/5.0))
 history_page = clampi(history_page,0,pages-1)
 if entries.is_empty():
  centered(modal,"Nenhuma expedicao registrada.",Vector2(530,350),Vector2(675,50),20)
 for i in range(history_page*5,mini(entries.size(),history_page*5+5)):
  var entry: Dictionary = entries[i]
  var result_text: String = "%s | %s | %d/%d | +%d XP" % [HEROES[entry.hero]["name"],"Vitoria" if entry.won else "Derrota",entry.stage,entry.total,entry.xp]
  centered(modal,result_text,Vector2(530,312+(i%5)*43),Vector2(675,38),19,Color("96d7a5") if entry.won else Color("e79991"))
 var previous: Button = button(modal,"Anterior",Vector2(550,540),Vector2(180,48),change_history_page.bind(-1))
 previous.disabled = history_page == 0
 centered(modal,"%d / %d" % [history_page+1,pages],Vector2(730,540),Vector2(240,48),18)
 var following: Button = button(modal,"Proxima",Vector2(970,540),Vector2(180,48),change_history_page.bind(1))
 following.disabled = history_page>=pages-1
 if not progress.error_message.is_empty():
  centered(modal,progress.error_message,Vector2(100,590),Vector2(1080,35),17,Color("f2a58c"))
 button(modal,"Voltar",Vector2(490,635),Vector2(300,55),leave_progress)
 queue_redraw()


# Configuracoes locais nao alteram RNG, economia ou salvamento da expedicao.
func load_settings() -> void:
 var config = ConfigFile.new()
 if config.load(SETTINGS_PATH) == OK:
  var stored_fps: Variant = config.get_value("video","fps",60)
  if stored_fps is int and stored_fps in [30,60]:
   fps_limit = stored_fps
  var stored_particles: Variant = config.get_value("video","particles",true)
  if stored_particles is bool:
   ambient_particles = stored_particles
  var stored_motion: Variant = config.get_value("video","card_motion",true)
  if stored_motion is bool:
   card_motion = stored_motion
  var stored_confirm: Variant = config.get_value("controls","confirm_cards",confirm_cards)
  if stored_confirm is bool:
   confirm_cards = stored_confirm
  var stored_music: Variant = config.get_value("audio","music",45)
  if stored_music is int:
   music_volume = clampi(stored_music,0,100)
  var stored_effects: Variant = config.get_value("audio","effects",65)
  if stored_effects is int:
   effects_volume = clampi(stored_effects,0,100)
 Engine.max_fps = fps_limit
 game_audio.set_volumes(music_volume,effects_volume)

func save_settings() -> void:
 var config = ConfigFile.new()
 config.set_value("video","fps",fps_limit)
 config.set_value("video","particles",ambient_particles)
 config.set_value("video","card_motion",card_motion)
 config.set_value("controls","confirm_cards",confirm_cards)
 config.set_value("audio","music",music_volume)
 config.set_value("audio","effects",effects_volume)
 game_audio.set_volumes(music_volume,effects_volume)
 Engine.max_fps = fps_limit
 settings_notice = "Configuracoes salvas." if config.save(SETTINGS_PATH)==OK else "Configuracoes aplicadas, mas nao foi possivel gravar."
 queue_redraw()

func open_settings(destination: String) -> void:
 if phase not in ["menu","route"] or inspector.get_child_count()>0:
  return
 settings_return = destination
 settings_notice = ""
 show_settings()

func toggle_setting(key: String) -> void:
 if phase != "settings":
  return
 match key:
  "fps": fps_limit = 30 if fps_limit == 60 else 60
  "particles": ambient_particles = not ambient_particles
  "card_motion": card_motion = not card_motion
  "confirm_cards": confirm_cards = not confirm_cards
  _: return
 save_settings()
 show_settings()

func set_economy_mode() -> void:
 if phase != "settings":
  return
 fps_limit = 30
 ambient_particles = false
 card_motion = false
 save_settings()
 show_settings()

func leave_settings() -> void:
 if settings_return == "route":
  show_route()
 else:
  show_menu()

func adjust_volume(channel: String, amount: int) -> void:
 if phase != "settings":
  return
 if channel == "music":
  music_volume = clampi(music_volume+amount,0,100)
 elif channel == "effects":
  effects_volume = clampi(effects_volume+amount,0,100)
 else:
  return
 save_settings()
 if channel == "effects":
  game_audio.cue("card")
 show_settings()

func show_settings() -> void:
 phase = "settings"
 panel("Configuracoes","Desempenho, audio e conforto visual")
 var entries: Array = [
  ["Limite de quadros","%d FPS" % fps_limit,"fps"],
  ["Particulas ambientais","Ligadas" if ambient_particles else "Desligadas","particles"],
  ["Animacoes de compra e descarte","Ligadas" if card_motion else "Desligadas","card_motion"],
  ["Confirmar carta antes de jogar","Sim" if confirm_cards else "Nao","confirm_cards"]
 ]
 for i in range(entries.size()):
  var row: Array = entries[i]
  label(modal,row[0],Vector2(235,218+i*48),Vector2(590,42),20)
  button(modal,row[1],Vector2(825,218+i*48),Vector2(220,42),toggle_setting.bind(row[2]))
 for i in range(2):
  var channel: String = "music" if i==0 else "effects"
  var volume: int = music_volume if i==0 else effects_volume
  var y: float = 410.0+i*48.0
  label(modal,"Volume da musica" if i==0 else "Volume dos efeitos",Vector2(235,y),Vector2(590,44),20)
  button(modal,"-",Vector2(825,y),Vector2(48,44),adjust_volume.bind(channel,-10))
  centered(modal,"%d%%" % volume,Vector2(878,y),Vector2(110,44),20,GOLD)
  button(modal,"+",Vector2(997,y),Vector2(48,44),adjust_volume.bind(channel,10))
 button(modal,"Modo economico",Vector2(430,510),Vector2(420,48),set_economy_mode)
 centered(modal,settings_notice,Vector2(100,568),Vector2(1080,35),17)
 button(modal,"Voltar",Vector2(490,620),Vector2(300,55),leave_settings)
 queue_redraw()

# Escape e o botao Voltar do Android fecham a camada atual, sem jogar cartas.
func _unhandled_key_input(event: InputEvent) -> void:
 if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
  handle_back()
  get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
 if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_instance_valid(inspector):
  handle_back()

func handle_back() -> void:
 if inspector.get_child_count()>0:
  close_inspection()
  return
 if phase == "combat" and busy:
  return
 match phase:
  "settings": leave_settings()
  "profile": leave_progress()
  "hero_selection", "confirm_new", "finished": show_menu()
  "shop": leave_shop()
  "route", "combat", "reward", "event", "event_result": save_and_menu()
  "menu":
   if OS.get_name()=="Android":
    get_tree().quit()

# Permite recuperar XP se a gravacao do perfil falhar temporariamente.
func retry_profile_result(won: bool) -> void:
 if phase != "finished" or not run_result.is_empty():
  return
 record_expedition(won)
 if run_result.is_empty():
  float_feedback("Falha ao salvar perfil",Vector2(640,80),Color("f2a58c"))
  return
 # Reconstroi a tela sem conceder XP novamente.
 phase = "result_retry"
 finish_run(won)


# Consulta ampliada da mao. Nao consome energia, cartas nem RNG.
func open_card_preview(index: int) -> void:
 if phase != "combat" or busy or inspector.get_child_count()>0:
  return
 if index<0 or index>=hand.size():
  return
 preview_index = index
 preview_card_id = str(hand[index])
 hud.hide()
 hand_ui.hide()
 modal.hide()
 show_card_preview()

func show_card_preview() -> void:
 if phase!="combat" or busy or preview_index<0 or preview_index>=hand.size() or hand[preview_index]!=preview_card_id:
  close_inspection()
  return
 clear_ui(inspector)
 var cover = ColorRect.new()
 cover.name = "CardPreview"
 cover.size = Vector2(1280,720)
 cover.color = Color(0.035,0.045,0.07,0.98)
 cover.mouse_filter = Control.MOUSE_FILTER_STOP
 inspector.add_child(cover)
 var data: Dictionary = card_data(preview_card_id)
 centered(cover,"Carta %d de %d" % [preview_index+1,hand.size()],Vector2(100,38),Vector2(1080,42),26,GOLD)
 var card: Button = make_card(cover,preview_card_id,Vector2(145,145),Callable(),false,true)
 card.scale = Vector2(2.0,2.0)
 var heading: Label = centered(cover,data.name,Vector2(475,140),Vector2(650,64),36,GOLD)
 heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 centered(cover,"%s  |  %s" % [card_rarity(preview_card_id),card_type_name(str(data.kind))],Vector2(475,210),Vector2(650,36),22,rarity_color(preview_card_id))
 var details: Label = centered(cover,data.desc,Vector2(485,250),Vector2(630,105),26)
 details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 details.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 var allowed: bool = data.kind!="curse" and int(data.cost)<=energy
 var explanation: String = "Energia: %d / Custo: %d" % [energy,data.cost]
 if data.kind=="curse":
  explanation = "Esta carta nao pode ser jogada."
 elif not allowed:
  explanation = "Energia insuficiente: faltam %d." % (int(data.cost)-energy)
 var prediction: Label = centered(cover,card_forecast(data),Vector2(475,354),Vector2(650,72),21,GOLD)
 prediction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 prediction.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 centered(cover,explanation,Vector2(475,430),Vector2(650,48),23,Color("96d7a5") if allowed else Color("f2a58c"))
 var use: Button = button(cover,"Jogar carta",Vector2(550,490),Vector2(500,72),confirm_card_preview)
 use.disabled = not allowed
 var previous: Button = button(cover,"Anterior",Vector2(145,624),Vector2(220,58),change_card_preview.bind(-1))
 previous.disabled = preview_index==0
 var following: Button = button(cover,"Proxima",Vector2(915,624),Vector2(220,58),change_card_preview.bind(1))
 following.disabled = preview_index>=hand.size()-1
 var cancel: Button = button(cover,"Cancelar",Vector2(490,624),Vector2(300,58),close_inspection)
 cancel.grab_focus()

func change_card_preview(direction: int) -> void:
 if inspector.get_child_count()==0 or inspector.get_child(0).name!="CardPreview" or busy or phase!="combat":
  return
 var next_index: int = preview_index+direction
 if next_index<0 or next_index>=hand.size():
  return
 preview_index = next_index
 preview_card_id = str(hand[preview_index])
 show_card_preview()

func confirm_card_preview() -> void:
 if inspector.get_child_count()==0 or inspector.get_child(0).name!="CardPreview" or busy or phase!="combat":
  return
 if preview_index<0 or preview_index>=hand.size() or hand[preview_index]!=preview_card_id:
  close_inspection()
  return
 var data: Dictionary = card_data(preview_card_id)
 if data.kind=="curse" or int(data.cost)>energy:
  return
 var index: int = preview_index
 close_inspection()
 await play_card(index)


# A mesma formula alimenta a previa e o combate, sem consumir modificadores.
func direct_damage_value(data: Dictionary) -> int:
 var total: int = int(data.value)+focus_bonus
 if data.kind=="rupture":
  total += mini(4,bleed)*2
 if relics.has("fang") and not first_damage_used:
  total += 4
 return total

func card_forecast(data: Dictionary) -> String:
 var kind: String = str(data.kind)
 var value: int = int(data.value)
 if kind in ["attack","combo","pierce","attack_draw","drain","rupture"]:
  var raw: int = direct_damage_value(data)
  var absorbed: int = 0 if kind=="pierce" else mini(enemy_block,raw)
  var damage: int = mini(enemy_hp,maxi(0,raw-absorbed))
  var result: String = "Previsao: %d dano real" % damage
  if absorbed>0:
   result += " | %d absorvido" % absorbed
  if kind=="drain":
   result += "\nCura: %d HP" % mini(max_hp-hp,floori(float(damage)/2.0))
  elif kind=="rupture":
   result += "\nConsome %d sangramentos" % mini(4,bleed)
  elif kind=="combo":
   result += " | +%d bloqueio" % value
  elif kind=="attack_draw" and damage<enemy_hp:
   result += " | Compra 1 carta se houver espaco e cartas"
  return result
 match kind:
  "heal": return "Cura efetiva: %d HP" % mini(max_hp-hp,value)
  "block","block_draw","blood_guard": return "Bloqueio apos jogar: %d" % (block+value)
  "poison": return "Sangramento apos jogar: %d" % (bleed+value)
  "focus": return "Foco apos jogar: +%d dano" % (focus_bonus+value)
  "weak": return "Fraqueza apos jogar: -%d por golpe" % (enemy_weak+value)
  "draw":
   var available: int = draw_pile.size()+discard.size()
   return "Compra prevista: %d cartas" % mini(value,mini(8-hand.size(),available))
 return ""

func incoming_forecast() -> String:
 if bleed>=enemy_hp and enemy_hp>0:
  return "Sangramento pode derrotar o inimigo antes da acao."
 if intent_kind not in ["attack","heavy","double"]:
  return "Sem ataque anunciado neste turno."
 var hits: int = 2 if intent_kind=="double" else 1
 var total: int = hits*maxi(0,intent-enemy_weak)
 var damage: int = mini(hp,maxi(0,total-block))
 return "Se encerrar agora: %d dano recebido" % damage

const GUIDE = [
 ["1. O turno",["Voce inicia cada turno com energia e compra cartas. Cada carta indica seu custo.","Escolha as cartas que deseja usar. No modo de confirmacao, toque para ampliar e confirme para jogar.","Ao encerrar o turno, sua mao vai para o descarte. O inimigo age e voce compra uma nova mao."]],
 ["2. Ataque e defesa",["A intencao do inimigo mostra o que ele fara ao encerrar seu turno. Use bloqueio para reduzir o dano.","Sangramento causa dano antes da acao inimiga, ignora escudo e diminui em 1 por turno.","Foco aumenta o proximo dano direto. Fraqueza reduz cada golpe da proxima acao ofensiva do inimigo."]],
 ["3. A expedicao",["Escolha uma sala conectada no mapa. Combates rendem ouro e cartas; elites tambem concedem reliquias.","Descanse para recuperar vida. Eventos oferecem escolhas e o mercador vende cartas, pocoes e melhorias.","Derrote o chefe final. Vitorias e derrotas registram XP permanente e desbloqueiam pocoes iniciais. O jogo salva nos estados estaveis."]]
]

func open_guide() -> void:
 if phase not in ["menu","combat"] or inspector.get_child_count()>0 or (phase=="combat" and busy):
  return
 guide_page = 0
 hud.hide()
 hand_ui.hide()
 modal.hide()
 show_guide()

func show_guide() -> void:
 clear_ui(inspector)
 var cover = ColorRect.new()
 cover.name = "Guide"
 cover.size = Vector2(1280,720)
 cover.color = Color(0.035,0.045,0.07,0.98)
 cover.mouse_filter = Control.MOUSE_FILTER_STOP
 inspector.add_child(cover)
 var page: Array = GUIDE[guide_page]
 centered(cover,"COMO JOGAR",Vector2(100,40),Vector2(1080,55),36,GOLD)
 centered(cover,page[0],Vector2(100,108),Vector2(1080,48),28,GOLD)
 for i in range(page[1].size()):
  var body: Label = centered(cover,page[1][i],Vector2(185,178+i*123),Vector2(910,108),24)
  body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 var back: Button = button(cover,"Anterior",Vector2(145,620),Vector2(220,60),change_guide_page.bind(-1))
 back.disabled = guide_page==0
 var next: Button = button(cover,"Proxima",Vector2(915,620),Vector2(220,60),change_guide_page.bind(1))
 next.disabled = guide_page==GUIDE.size()-1
 centered(cover,"%d / %d" % [guide_page+1,GUIDE.size()],Vector2(540,566),Vector2(200,40),20)
 button(cover,"Fechar",Vector2(490,620),Vector2(300,60),close_inspection).grab_focus()

func change_guide_page(direction: int) -> void:
 if inspector.get_child_count()==0 or inspector.get_child(0).name!="Guide":
  return
 guide_page = clampi(guide_page+direction,0,GUIDE.size()-1)
 show_guide()

# Classificacao visual, sem alterar raridades, custos ou recompensas.
func card_type_name(kind: String) -> String:
 match kind:
  "attack","pierce","drain","rupture","attack_draw": return "Ataque"
  "block","block_draw","blood_guard": return "Defesa"
  "combo": return "Ataque e defesa"
  "heal": return "Cura"
  "poison","weak": return "Efeito no inimigo"
  "focus","draw": return "Suporte"
  "curse": return "Inutilizavel"
 return "Especial"


# Paletas de apresentacao: nao interferem nas estatisticas.
func hero_accent(id: String) -> Color:
 match id:
  "warrior": return Color("dfbb77")
  "mage": return Color("91c7ef")
  "renegade": return Color("c5a6e9")
 return GOLD

func room_accent(id: String) -> Color:
 match id:
  "blood": return Color("8ca9d4")
  "demon": return Color("db9677")
  "rest": return Color("8ccaa6")
  "event": return Color("c2a1e0")
  "wizard": return Color("e58a8a")
 return GOLD

func menu_side_panels(saved: Dictionary) -> void:
 for x in [65,900]:
  var frame = Panel.new()
  frame.position = Vector2(x,326)
  frame.size = Vector2(315,158)
  frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
  frame.add_theme_stylebox_override("panel",style(Color(0.09,0.12,0.17,0.90),Color("74644b")))
  modal.add_child(frame)
 centered(modal,"EXPEDICAO",Vector2(75,335),Vector2(295,28),17,GOLD)
 if saved.is_empty():
  centered(modal,"Nenhuma partida ativa",Vector2(75,386),Vector2(295,38),17)
 else:
  var hero: Dictionary = HEROES[saved.hero]
  centered(modal,str(hero.name),Vector2(75,367),Vector2(295,30),23,hero_accent(saved.hero))
  centered(modal,"Etapa %d/%d  |  %d ouro" % [saved.stage+1,saved.route_rows.size(),saved.gold],Vector2(75,401),Vector2(295,28),16)
  centered(modal,"Vida %d/%d" % [saved.hp,saved.max_hp],Vector2(75,433),Vector2(295,28),16)
 centered(modal,"REGISTRO",Vector2(910,335),Vector2(295,28),17,GOLD)
 centered(modal,"Nivel %d" % progress.level(),Vector2(910,367),Vector2(295,32),23)
 centered(modal,"%d vitorias  |  %d derrotas" % [progress.data.wins,progress.data.losses],Vector2(910,405),Vector2(295,28),16)


# Informacoes derivadas dos valores existentes; nenhum custo ou efeito muda.
func shop_upgrade_hint(id: String) -> String:
 if shop_upgraded:
  return "Melhoria ja utilizada nesta etapa."
 if not can_upgrade_card(id):
  return "Esta carta nao pode ser melhorada."
 if gold<SHOP_UPGRADE_PRICE:
  return "Faltam %d ouro para melhorar." % (SHOP_UPGRADE_PRICE-gold)
 return "Melhoria: "+str(card_data(id+"+").desc)

func event_hint(id: String) -> String:
 match id:
  "chest":
   return "Risco fatal: voce possui %d HP." % hp if hp<=8 else "Apos aceitar: %d HP e %d ouro." % [hp-8,gold+30]
  "fountain":
   return "Cura efetiva: %d HP." % mini(18,max_hp-hp)
  "altar":
   return "A maldicao ocupa espaco na mao e nao pode ser jogada."
  "gamble":
   return "Risco fatal se perder a aposta." if hp<=10 else "Vitoria: +25 ouro. Derrota: -10 HP."
 return ""

func potion_status(id: String) -> String:
 if phase!="combat":
  return "Uso apenas em combate"
 if busy:
  return "Aguarde a acao"
 if id=="heal" and hp>=max_hp:
  return "Vida cheia"
 if id=="energy" and energy>=MAX_COMBAT_ENERGY:
  return "Energia no maximo"
 return "Disponivel"

# Icone vetorial simples, original e independente dos assets licenciados.
func add_potion_bottle(parent: Node,id: String,at: Vector2,tint: Color) -> void:
 var root = Node2D.new()
 root.position = at
 parent.add_child(root)
 var glass = Polygon2D.new()
 glass.polygon = PackedVector2Array([Vector2(26,12),Vector2(54,12),Vector2(54,38),Vector2(73,58),Vector2(73,94),Vector2(63,108),Vector2(17,108),Vector2(7,94),Vector2(7,58),Vector2(26,38)])
 glass.color = Color("d4dde4")
 root.add_child(glass)
 var liquid = Polygon2D.new()
 liquid.polygon = PackedVector2Array([Vector2(13,63),Vector2(67,63),Vector2(67,92),Vector2(60,101),Vector2(20,101),Vector2(13,92)])
 liquid.color = tint
 root.add_child(liquid)
 var cork = Polygon2D.new()
 cork.polygon = PackedVector2Array([Vector2(23,3),Vector2(57,3),Vector2(55,18),Vector2(25,18)])
 cork.color = Color("b48a62")
 root.add_child(cork)
 var shine = Line2D.new()
 shine.width = 4.0
 shine.default_color = Color(1,1,1,0.6)
 shine.add_point(Vector2(18,65))
 shine.add_point(Vector2(18,85))
 root.add_child(shine)
 var symbols: Dictionary = {"heal":"+","energy":"E","guard":"D","power":"P"}
 centered(root,str(symbols.get(id,"?")),Vector2(20,64),Vector2(40,32),24,Color("202632"))

func open_duel_lab() -> void:
 if phase=="menu" and inspector.get_child_count()==0:
  get_tree().change_scene_to_file("res://duel_lab.tscn")
