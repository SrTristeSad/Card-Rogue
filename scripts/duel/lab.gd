extends Control
const DuelEngine = preload("res://scripts/duel/engine.gd")
const Catalog = preload("res://scripts/duel/cards.gd")
const AI = preload("res://scripts/duel/ai.gd")
var game = DuelEngine.new()
var root: VBoxContainer
var champion: String = "warrior"
var rival: String = "mage"
var status: String = ""
var event_cursor: int = 0

func _ready() -> void:
 var shade = ColorRect.new()
 shade.color = Color("151b27")
 shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(shade)
 var margin = MarginContainer.new()
 margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for edge in ["left","right","top","bottom"]:
  margin.add_theme_constant_override("margin_"+edge,24)
 add_child(margin)
 root = VBoxContainer.new()
 root.add_theme_constant_override("separation",9)
 margin.add_child(root)
 show_selection()

func clear() -> void:
 for child in root.get_children():
  root.remove_child(child)
  child.queue_free()

func line(parent: Node, value: String, size_value: int = 20) -> Label:
 var label = Label.new()
 label.text = value
 label.add_theme_font_size_override("font_size",size_value)
 label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 parent.add_child(label)
 return label

func action(parent: Node, value: String, callback: Callable, disabled: bool = false) -> Button:
 var b = Button.new()
 b.text = value
 b.custom_minimum_size = Vector2(0,44)
 b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 b.add_theme_font_size_override("font_size",18)
 b.disabled = disabled
 b.pressed.connect(callback)
 parent.add_child(b)
 return b

func show_selection() -> void:
 clear()
 line(root,"CARD ROGUE | Laboratorio de duelos",32)
 line(root,"Regras experimentais. A expedicao antiga nao sera modificada.")
 var names: Dictionary = {"warrior":"Guerreiro","mage":"Mago","renegade":"Renegado","hunter":"Cacadora","samurai":"Samurai"}
 for id in Catalog.DECKS:
  action(root,names[id],start_duel.bind(id))
 action(root,"Voltar ao jogo",leave)

func start_duel(id: String) -> void:
 champion = id
 rival = "warrior" if id=="mage" else "mage"
 game.setup(Catalog.DECKS[champion],Catalog.DECKS[rival],randi())
 status = "Escolha um ataque ou prepare uma reacao."
 event_cursor = 0
 render()

func description(id: String) -> String:
 var c: Dictionary = Catalog.DATA[id]
 if c.type=="reaction":
  var duration: String = "ate ativar" if int(c.duration)==0 else "%d turno(s)" % int(c.duration)
  var triggers: Dictionary = {"attack":"qualquer ataque","heavy":"golpe nivel 2+","magic":"ataque magico","combo":"combo","low_hp":"ataque com vida <= 1/3"}
  var effects: Dictionary = {"shield":"bloqueia %d dano" % int(c.value),"counter":"contra-ataca %d" % int(c.value),"cancel":"cancela o ataque"}
  return "%s: %s | %s" % [triggers[c.trigger],effects[c.effect],duration]
 var hits: Array[String] = []
 for hit in c.hits:
  hits.append(str(hit))
 return "Dano "+ " + ".join(hits) + (" | magico" if c.school=="magic" else " | fisico")

func render() -> void:
 clear()
 var view: Dictionary = game.view_for(0)
 var own: Dictionary = view.own
 var enemy: Dictionary = view.opponent
 line(root,"DUELO EXPERIMENTAL | Rodada %d" % game.round_number,28)
 line(root,"Voce: %d/%d HP | Energia %d/%d | Ataque %s" % [own.hp,own.max_hp,own.energy,own.cap,"usado" if own.attacked else "disponivel"],24)
 line(root,"Inimigo: %d/%d HP | Energia %d | Mao %d | Reacoes ocultas %d/3" % [enemy.hp,enemy.max_hp,enemy.energy,enemy.hand_count,enemy.field_count],22)
 var field = HBoxContainer.new()
 root.add_child(field)
 for i in range(3):
  var slot: String = "Espaco vazio"
  if i<own.field.size():
   var entry: Dictionary = own.field[i]
   slot = "%s | %s" % [Catalog.DATA[entry.id].name,"ate ativar" if int(entry.remaining)==0 else "%d turno(s)" % int(entry.remaining)]
  var box: Label = line(field,slot,17)
  box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 line(root,"Mao %d/7 | Monte %d | 1 compra por turno" % [own.hand.size(),own.draw_count],18)
 var hand = GridContainer.new()
 hand.columns = 4
 hand.size_flags_vertical = Control.SIZE_EXPAND_FILL
 root.add_child(hand)
 for i in range(own.hand.size()):
  var id: String = own.hand[i]
  var c: Dictionary = Catalog.DATA[id]
  var why: String = game.invalid_reason(0,i)
  var card_box = VBoxContainer.new()
  card_box.custom_minimum_size = Vector2(280,135)
  card_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  hand.add_child(card_box)
  line(card_box,"%s | Nv.%d | %d energia" % [c.name,c.level,c.cost],19)
  line(card_box,description(id),16)
  action(card_box,("Preparar" if c.type=="reaction" else "Atacar") if why.is_empty() else why,play_card.bind(i),not why.is_empty())
 line(root,status,17)
 var controls = HBoxContainer.new()
 root.add_child(controls)
 if game.winner==-1:
  action(controls,"Encerrar turno",enemy_turn)
 else:
  action(controls,"Novo duelo",show_selection)
 action(controls,"Voltar ao menu",leave)

func collect_events() -> void:
 var lines: Array[String] = []
 while event_cursor<game.events.size():
  var event: Dictionary = game.events[event_cursor]
  event_cursor += 1
  var who: String = "Voce" if int(event.side)==0 else "Inimigo"
  match event.type:
   "prepared": lines.append(who+" preparou uma reacao")
   "attack": lines.append(who+" usou "+str(Catalog.DATA[event.id].name))
   "reaction": lines.append(who+" ativou "+str(Catalog.DATA[event.id].name))
   "damage": lines.append("%s perdeu %d HP" % [who,event.amount])
   "expired": lines.append(who+" perdeu reacao expirada")
   "fatigue": lines.append(who+" sofreu fadiga")
 if game.winner!=-1:
  lines.append("VITORIA!" if game.winner==0 else "DERROTA!")
 status = " | ".join(lines) if not lines.is_empty() else "Novo turno."
 if status.length()>350:
  status = status.right(350)

func play_card(index: int) -> void:
 if game.play(0,index):
  collect_events()
  render()

func enemy_turn() -> void:
 if not game.end_turn(0):
  return
 for i in range(8):
  if game.winner!=-1:
   break
  var choice: int = AI.choose(game.view_for(1))
  if choice<0 or not game.play(1,choice):
   break
 if game.winner==-1:
  game.end_turn(1)
 collect_events()
 render()

func leave() -> void:
 get_tree().change_scene_to_file("res://main.tscn")

func _unhandled_key_input(event: InputEvent) -> void:
 if event.is_action_pressed("ui_cancel"):
  leave()
