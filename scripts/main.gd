extends Control
const Cards = preload("res://scripts/cards.gd")
const Actor = preload("res://scripts/actor.gd")
const GOLD = Color("dfbb77")
const INK = Color("eae3d5")
var deck: Array = []
var draw_pile: Array = []
var discard: Array = []
var hand: Array = []
var hp = 72
var max_hp = 72
var enemy_hp = 0
var enemy_max = 0
var enemy_name = ""
var enemy_id = ""
var block = 0
var bleed = 0
var energy = 3
var turn = 1
var stage = 0
var gold = 0
var phase = "menu"
var busy = false
var intent = 0
var player_actor
var enemy_actor
var hud: Control
var hand_ui: Control
var modal: Control
var status: Label
var info: Label
var end_button: Button
var combat_log = ""
var rng = RandomNumberGenerator.new()

func _ready() -> void:
 rng.randomize()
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
 show_menu()

func _draw() -> void:
 draw_rect(Rect2(0,0,1280,720),Color("171b28"))
 draw_rect(Rect2(0,0,1280,430),Color("202b38"))
 # Cenario original provisório: silhuetas de ruinas e piso, sem assets externos.
 for i in range(12):
  var x = i * 121 - 35
  var h = 130 + (i * 37 % 105)
  draw_rect(Rect2(x,325-h,78,h),Color("2a3542"))
  draw_rect(Rect2(x-6,325-h,90,12),Color("39434d"))
  for j in range(3):
   draw_rect(Rect2(x+15+j*19,335-h,9,60),Color("26313e"))
 draw_rect(Rect2(0,325,1280,130),Color("343a42"))
 for row in range(4):
  var y = 330 + row * 33
  draw_line(Vector2(0,y),Vector2(1280,y),Color("252c35"),2)
  for col in range(12):
   var x = col*118 + (row%2)*59
   draw_line(Vector2(x,y),Vector2(x,y+33),Color("252c35"),2)
 draw_rect(Rect2(0,455,1280,265),Color("151923"))
 draw_line(Vector2(0,455),Vector2(1280,455),Color("8b704c"),2)
 if phase == "combat":
  draw_set_transform(Vector2(300,350),0,Vector2(1,0.25))
  draw_circle(Vector2.ZERO,70,Color(0,0,0,0.24))
  draw_set_transform(Vector2(970,350),0,Vector2(1,0.25))
  draw_circle(Vector2.ZERO,70,Color(0,0,0,0.24))
  draw_set_transform(Vector2.ZERO)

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
 shade.color = Color(0.06,0.08,0.12,0.94)
 shade.size = Vector2(1280,720)
 modal.add_child(shade)
 centered(modal,title_text,Vector2(100,96),Vector2(1080,60),44,GOLD)
 centered(modal,subtitle,Vector2(100,166),Vector2(1080,50),22)

func show_menu() -> void:
 phase = "menu"
 clear_ui(hud)
 clear_ui(hand_ui)
 panel("CARD ROGUE", "Prototipo 0.0.1  |  Roguelike de cartas")
 centered(modal,"Monte seu baralho. Escolha seu caminho. Sobreviva.",Vector2(100,260),Vector2(1080,50),24)
 button(modal,"Iniciar expedicao",Vector2(460,350),Vector2(360,70),new_run)
 centered(modal,"PC / Android  -  toque ou clique nas cartas",Vector2(100,590),Vector2(1080,40),18)
 queue_redraw()

func new_run() -> void:
 deck = Cards.START.duplicate()
 hp = max_hp
 gold = 0
 stage = 0
 show_route()

func show_route() -> void:
 phase = "route"
 clear_ui(hud)
 clear_ui(hand_ui)
 remove_actors()
 panel("Escolha seu caminho", "Vida %d/%d   |   Ouro %d   |   Baralho: %d cartas" % [hp,max_hp,gold,deck.size()])
 centered(modal,"Etapa %d de 4" % (stage+1),Vector2(100,230),Vector2(1080,40),26)
 if stage >= 3:
  button(modal,"CHEFE - Mago maligno",Vector2(420,340),Vector2(440,85),start_battle.bind("wizard"))
 else:
  button(modal,"Combate\nMonstro de sangue",Vector2(140,330),Vector2(300,95),start_battle.bind("blood"))
  button(modal,"Elite\nDemonio",Vector2(490,330),Vector2(300,95),start_battle.bind("demon"))
  button(modal,"Descanso\nRecupere 12 de vida",Vector2(840,330),Vector2(300,95),rest)
 if stage < 3:
  centered(modal,"O descanso consome uma etapa. Elites concedem mais ouro.",Vector2(100,520),Vector2(1080,40),18)
 queue_redraw()

func rest() -> void:
 hp = mini(max_hp,hp+12)
 stage += 1
 show_route()

func remove_actors() -> void:
 for a in [player_actor,enemy_actor]:
  if is_instance_valid(a):
   a.queue_free()
 player_actor = null
 enemy_actor = null

func start_battle(id: String) -> void:
 clear_ui(modal)
 clear_ui(hud)
 clear_ui(hand_ui)
 remove_actors()
 phase = "combat"
 busy = false
 enemy_id = id
 enemy_name = {"blood":"Monstro de sangue","demon":"Demonio","wizard":"Mago maligno"}[id]
 enemy_max = {"blood":32,"demon":48,"wizard":78}[id] + stage*3
 enemy_hp = enemy_max
 block = 0
 bleed = 0
 energy = 3
 turn = 1
 hand.clear()
 discard.clear()
 draw_pile = deck.duplicate()
 draw_pile.shuffle()
 player_actor = Actor.new()
 add_child(player_actor)
 move_child(player_actor,0)
 player_actor.position = Vector2(300,350)
 player_actor.configure("warrior",false)
 enemy_actor = Actor.new()
 add_child(enemy_actor)
 move_child(enemy_actor,0)
 enemy_actor.position = Vector2(970,350)
 enemy_actor.configure(id,true)
 combat_log = "Escolha uma carta."
 intent = next_intent()
 draw_cards(5)
 refresh()
 queue_redraw()

func next_intent() -> int:
 var base = {"blood":7,"demon":10,"wizard":13}[enemy_id]
 return base + (4 if turn % 3 == 0 else 0)

func draw_cards(count: int) -> void:
 for i in range(count):
  if hand.size() >= 7:
   break
  if draw_pile.is_empty():
   if discard.is_empty():
    break
   draw_pile = discard.duplicate()
   discard.clear()
   draw_pile.shuffle()
  hand.append(draw_pile.pop_back())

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
 label(hud,"EXPEDICAO  %d/4" % (stage+1),Vector2(25,15),Vector2(280,34),22,GOLD)
 centered(hud,"TURNO %d" % turn,Vector2(480,15),Vector2(320,35),22,GOLD)
 label(hud,"OURO %d" % gold,Vector2(1080,15),Vector2(180,35),22,GOLD)
 centered(hud,"Guerreiro  %d/%d" % [hp,max_hp],Vector2(185,366),Vector2(230,28),19)
 bar(hud,Vector2(185,397),hp,max_hp,Color("73ad83"))
 centered(hud,"Bloqueio: %d" % block,Vector2(185,414),Vector2(230,30),18,Color("a8cde3"))
 centered(hud,"%s  %d/%d" % [enemy_name,enemy_hp,enemy_max],Vector2(830,366),Vector2(280,28),19)
 bar(hud,Vector2(855,397),enemy_hp,enemy_max,Color("d47a70"))
 centered(hud,"Sangramento: %d" % bleed,Vector2(855,414),Vector2(230,30),18,Color("e79991"))
 centered(hud,"PROXIMO ATAQUE: %d" % intent,Vector2(795,76),Vector2(350,36),23,Color("f2a58c"))
 centered(hud,combat_log,Vector2(360,110),Vector2(560,50),20)
 label(hud,"ENERGIA",Vector2(25,487),Vector2(140,30),20,GOLD)
 label(hud,"%d / 3" % energy,Vector2(25,518),Vector2(140,55),36)
 label(hud,"Compra: %d\nDescarte: %d" % [draw_pile.size(),discard.size()],Vector2(25,600),Vector2(145,60),18)
 end_button = button(hud,"Encerrar\nturno",Vector2(1120,530),Vector2(140,82),end_turn)
 end_button.disabled = busy
 var spacing = minf(145.0, 935.0/maxi(1,hand.size()))
 var start_x = (1280.0 - spacing * hand.size())/2.0
 for i in range(hand.size()):
  make_card(hand_ui,hand[i],Vector2(start_x+i*spacing,477),play_card.bind(i),busy or Cards.DATA[hand[i]]["cost"]>energy)

func make_card(parent: Node, id: String, pos: Vector2, callback: Callable, disabled: bool = false) -> void:
 var data: Dictionary = Cards.DATA[id]
 var b = Button.new()
 b.position = pos
 b.size = Vector2(132,222)
 b.flat = true
 b.disabled = disabled
 b.tooltip_text = "%s (%d energia)\n%s" % [data.name,data.cost,data.desc]
 b.pressed.connect(callback)
 parent.add_child(b)
 var tex = TextureRect.new()
 tex.texture = load("res://assets/cards/%s.png" % data.frame)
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
 art.texture = load("res://assets/cards/portrait_" + id + ".png")
 art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 art.position = Vector2(9,34)
 art.size = Vector2(114,100)
 art.mouse_filter = Control.MOUSE_FILTER_IGNORE
 b.add_child(art)
 var name_label = centered(b,data.name,Vector2(19,10),Vector2(105,28),13,Color("20222a"))
 name_label.add_theme_constant_override("outline_size",0)
 var desc = centered(b,data.desc,Vector2(13,133),Vector2(106,73),14,Color("20222a"))
 desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 var cost = centered(b,str(data.cost),Vector2(1,1),Vector2(25,25),18,Color.WHITE)
 cost.add_theme_color_override("font_outline_color",Color("222b40"))
 cost.add_theme_constant_override("outline_size",6)
 if disabled:
  b.modulate = Color(0.57,0.57,0.57)
 else:
  b.mouse_entered.connect(func(): b.position.y = pos.y-8)
  b.mouse_exited.connect(func(): b.position.y = pos.y)

func play_card(index: int) -> void:
 if busy or phase != "combat" or index >= hand.size():
  return
 var id: String = hand[index]
 var d: Dictionary = Cards.DATA[id]
 if d.cost > energy:
  return
 busy = true
 energy -= d.cost
 hand.remove_at(index)
 combat_log = d.name
 refresh()
 match d.kind:
  "attack", "combo", "poison":
   player_actor.act("special" if id == "heavy" or id == "combo" else "attack")
   var tween = create_tween()
   tween.tween_property(player_actor,"position:x",700.0,0.18)
   tween.tween_property(player_actor,"position:x",300.0,0.25).set_delay(0.15)
   await get_tree().create_timer(0.22).timeout
   if d.kind == "poison":
    bleed += d.value
   else:
    enemy_hp = maxi(0,enemy_hp-d.value)
    if d.kind == "combo":
     block += d.value
   if enemy_hp > 0:
    enemy_actor.act("hurt")
   await tween.finished
  "block":
   block += d.value
  "heal":
   hp = mini(max_hp,hp+d.value)
  "draw":
   draw_cards(d.value)
 discard.append(id)
 if enemy_hp <= 0:
  await win_battle()
  return
 busy = false
 refresh()

func end_turn() -> void:
 if busy or phase != "combat":
  return
 busy = true
 discard.append_array(hand)
 hand.clear()
 combat_log = "Turno do inimigo"
 refresh()
 if bleed > 0:
  enemy_hp = maxi(0,enemy_hp-bleed)
  bleed -= 1
  if enemy_hp <= 0:
   await win_battle()
   return
  enemy_actor.act("hurt")
  await get_tree().create_timer(0.35).timeout
 enemy_actor.act("special" if turn%3==0 else "attack")
 var tween = create_tween()
 tween.tween_property(enemy_actor,"position:x",575.0,0.20)
 tween.tween_property(enemy_actor,"position:x",970.0,0.27).set_delay(0.17)
 await get_tree().create_timer(0.24).timeout
 var damage = maxi(0,intent-block)
 hp = maxi(0,hp-damage)
 block = 0
 combat_log = "Voce recebeu %d de dano." % damage
 if damage > 0 and hp > 0:
  player_actor.act("hurt")
 await tween.finished
 if hp <= 0:
  player_actor.act("death")
  await get_tree().create_timer(0.7).timeout
  finish_run(false)
  return
 turn += 1
 energy = 3
 intent = next_intent()
 draw_cards(5)
 busy = false
 refresh()

func win_battle() -> void:
 enemy_actor.act("death")
 combat_log = "Vitoria!"
 refresh()
 await get_tree().create_timer(0.75).timeout
 gold += 30 if enemy_id == "demon" else (60 if enemy_id == "wizard" else 15)
 stage += 1
 if stage >= 4:
  finish_run(true)
  return
 phase = "reward"
 clear_ui(hand_ui)
 clear_ui(hud)
 panel("Vitoria!", "Escolha uma carta para adicionar ao baralho.")
 var options = Cards.REWARDS.duplicate()
 options.shuffle()
 for i in range(3):
  make_card(modal,options[i],Vector2(420+i*154,270),take_reward.bind(options[i]))
 button(modal,"Pular recompensa",Vector2(490,555),Vector2(300,60),show_route)

func take_reward(id: String) -> void:
 if phase != "reward":
  return
 deck.append(id)
 show_route()

func finish_run(won: bool) -> void:
 phase = "finished"
 clear_ui(hud)
 clear_ui(hand_ui)
 remove_actors()
 panel("Expedicao concluida!" if won else "Voce foi derrotado", "Ouro: %d  |  Cartas: %d  |  Etapas: %d/4" % [gold,deck.size(),stage])
 button(modal,"Nova expedicao",Vector2(460,330),Vector2(360,65),new_run)
 button(modal,"Menu",Vector2(460,415),Vector2(360,65),show_menu)
 queue_redraw()
