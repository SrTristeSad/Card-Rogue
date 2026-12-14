extends Control
const DuelEngine = preload("res://scripts/duel/engine.gd")
const Catalog = preload("res://scripts/duel/cards.gd")
const AI = preload("res://scripts/duel/ai.gd")
const Champions = preload("res://scripts/duel/champions.gd")
var profile = Champions.new()
var selected_slot: int = -1
var selected_identity: String = ""
var duel_id: String = ""
var result_saved: bool = false
var earned_xp: int = 0
var earned_gold: int = 0
var editor_slot: int = -1
var editor_identity: String = ""
var draft_deck: Array = []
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
 var scroll = ScrollContainer.new()
 scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 margin.add_child(scroll)
 root = VBoxContainer.new()
 root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 root.size_flags_vertical = Control.SIZE_EXPAND_FILL
 root.add_theme_constant_override("separation",9)
 scroll.add_child(root)
 profile.load_profile()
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
 line(root,"CARD ROGUE | Seus campeoes",32)
 line(root,"Dois espacos independentes. Pontos confirmados nao podem ser removidos.")
 line(root,"Ouro compartilhado: %d" % profile.data.gold,24)
 action(root,"Loja de cartas",show_shop,not profile.readable)
 if not profile.error_message.is_empty():
  line(root,profile.error_message)
 for slot in range(2):
  var entry: Dictionary = profile.data.slots[slot]
  line(root,"CAMPEAO %d" % (slot+1),24)
  if entry.is_empty():
   action(root,"Criar campeao",show_create.bind(slot),not profile.readable)
  else:
   var lv: int = Champions.level_for(int(entry.xp))
   line(root,"%s | Nivel %d | %d XP | %d pontos livres" % [Champions.CLASS_NAMES[entry["class"]],lv,entry.xp,Champions.available(entry)])
   var row = HBoxContainer.new()
   root.add_child(row)
   action(row,"Duelo",start_duel.bind(slot),not profile.readable)
   action(row,"Evoluir",show_attributes.bind(slot),not profile.readable)
   action(row,"Baralho",open_deck_editor.bind(slot),not profile.readable)
   action(row,"Apagar",confirm_delete.bind(slot),not profile.readable)
 action(root,"Voltar ao jogo",leave)

func show_create(slot: int) -> void:
 clear()
 line(root,"Criar campeao %d" % (slot+1),32)
 for id in Catalog.DECKS:
  action(root,Champions.CLASS_NAMES[id],create_champion.bind(slot,id))
 action(root,"Cancelar",show_selection)

func create_champion(slot: int,id: String) -> void:
 profile.create_champion(slot,id)
 show_selection()

func show_attributes(slot: int) -> void:
 if slot<0 or slot>=2 or profile.data.slots[slot].is_empty():
  show_selection()
  return
 clear()
 var entry: Dictionary = profile.data.slots[slot]
 var lv: int = Champions.level_for(int(entry.xp))
 line(root,"%s | Nivel %d" % [Champions.CLASS_NAMES[entry["class"]],lv],32)
 line(root,"XP %d / %d | Pontos livres: %d" % [entry.xp,Champions.threshold(lv+1),Champions.available(entry)])
 line(root,"A escolha e permanente. Apagar o campeao reinicia seu progresso.",18)
 if not profile.error_message.is_empty():
  line(root,profile.error_message,18)
 var grid = GridContainer.new()
 grid.columns = 2
 root.add_child(grid)
 var hints: Dictionary = {"strength":"+1 dano fisico a cada 2","intelligence":"+1 dano magico a cada 2","resistance":"+1 bloqueio por ponto","vitality":"+3 HP maximo por ponto","recovery":"+1 cura por ponto","energy":"+1 capacidade a cada 3","precision":"+2% de critico por ponto","agility":"+1 turno de esquiva a cada 3 (max. +2)","cunning":"+1 dano de reacao por ponto","technique":"+1 dano de combo por ponto"}
 for key in Champions.ATTRS:
  var row = VBoxContainer.new()
  row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  grid.add_child(row)
  line(row,"%s: %d/%d" % [Champions.NAMES[key],entry.attributes[key],Champions.ATTR_LIMIT],20)
  line(row,hints[key],16)
  action(row,"Investir 1 ponto",confirm_attribute.bind(slot,key,entry.id),Champions.available(entry)<=0 or int(entry.attributes[key])>=Champions.ATTR_LIMIT)
 action(root,"Voltar",show_selection)

func confirm_attribute(slot: int,key: String,identity: String) -> void:
 clear()
 line(root,"Investir 1 ponto em "+str(Champions.NAMES[key])+"?",30)
 line(root,"Esta escolha nao pode ser desfeita.")
 action(root,"Confirmar investimento",apply_attribute.bind(slot,key,identity))
 action(root,"Cancelar",show_attributes.bind(slot))

func apply_attribute(slot: int,key: String,identity: String) -> void:
 profile.allocate(slot,key,identity)
 show_attributes(slot)

func confirm_delete(slot: int) -> void:
 var entry: Dictionary = profile.data.slots[slot]
 if entry.is_empty():
  return
 clear()
 line(root,"Apagar "+str(Champions.CLASS_NAMES[entry["class"]])+"?",32)
 line(root,"Todo o XP e todos os atributos deste campeao serao perdidos. O outro espaco nao sera afetado.")
 action(root,"Apagar definitivamente",delete_champion.bind(slot,entry.id))
 action(root,"Cancelar",show_selection)

func delete_champion(slot: int,identity: String) -> void:
 profile.delete_champion(slot,identity)
 show_selection()

func start_duel(slot: int) -> void:
 var entry: Dictionary = profile.data.slots[slot]
 if entry.is_empty():
  return
 selected_slot = slot
 selected_identity = entry.id
 champion = entry["class"]
 rival = "warrior" if champion=="mage" else "mage"
 game.setup(entry.deck,Catalog.DECKS[rival],randi(),int(Champions.BASE_HP[champion]),int(Champions.BASE_HP[rival]),entry.attributes)
 duel_id = Crypto.new().generate_random_bytes(16).hex_encode()
 result_saved = false
 earned_xp = 0
 earned_gold = 0
 status = "Escolha um ataque ou prepare uma reacao."
 event_cursor = 0
 render()

func save_result() -> void:
 if game.winner==-1 or result_saved:
  return
 var eligible_loss: bool = game.round_number>=3 and int(game.sides[0].damage_dealt)>=15
 var old_gold: int = int(profile.data.gold)
 var result: int = profile.record_duel(selected_slot,selected_identity,duel_id,game.winner==0,eligible_loss)
 if result>=0:
  earned_xp = result
  earned_gold = int(profile.data.gold)-old_gold
  result_saved = true

func description(id: String) -> String:
 var c: Dictionary = game.effective_card(0,id)
 if c.type=="reaction":
  var duration: String = "ate ativar" if int(c.duration)==0 else "%d turno(s)" % int(c.duration)
  var triggers: Dictionary = {"attack":"qualquer ataque","heavy":"golpe nivel 2+","magic":"ataque magico","combo":"combo","low_hp":"ataque com vida <= 1/3"}
  var effects: Dictionary = {"shield":"bloqueia %d dano" % int(c.value),"counter":"contra-ataca %d" % int(c.value),"cancel":"cancela o ataque","heal":"cura ate %d HP" % int(c.value)}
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
 line(root,"%s | Rodada %d" % [Champions.CLASS_NAMES[champion],game.round_number],28)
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
 if game.winner!=-1:
  save_result()
  if result_saved:
   line(root,"Resultado salvo: +%d XP | +%d ouro" % [earned_xp,earned_gold],20)
  else:
   line(root,"Falha ao salvar XP. "+profile.error_message,18)
   action(root,"Tentar salvar novamente",render)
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
   "heal": lines.append("%s recuperou %d HP" % [who,event.amount])
   "critical": lines.append(who+" acertou um critico")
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

func base_description(id: String) -> String:
 var c: Dictionary = Catalog.DATA[id]
 if c.type=="reaction":
  var duration: String = "ate ativar" if int(c.duration)==0 else "%d turno(s)" % int(c.duration)
  var triggers: Dictionary = {"attack":"qualquer ataque","heavy":"ataque nivel 2+","magic":"ataque magico","combo":"combo","low_hp":"HP <= 1/3"}
  var effects: Dictionary = {"shield":"Bloqueio","counter":"Contra-ataque","cancel":"Cancela golpe","heal":"Cura"}
  return "%s %s | %s | %s" % [effects[c.effect],"" if c.effect=="cancel" else str(c.value),triggers[c.trigger],duration]
 var hits: Array[String] = []
 for hit in c.hits:
  hits.append(str(hit))
 return "Dano "+" + ".join(hits)+" | "+("Magico" if c.school=="magic" else "Fisico")

func card_summary(id: String) -> String:
 var c: Dictionary = Catalog.DATA[id]
 var restriction: String = Champions.CLASS_NAMES[Catalog.EXCLUSIVE[id]] if Catalog.EXCLUSIVE.has(id) else "Universal"
 return "%s | %s | Nv.%d | %d energia | %s" % [c.name,Catalog.RARITY_NAMES[Catalog.RARITY[id]],c.level,c.cost,restriction]

func show_shop() -> void:
 clear()
 line(root,"LOJA DE CARTAS | %d ouro" % profile.data.gold,32)
 line(root,"Compre copias com ouro ganho em duelos. Colecao compartilhada; sem sorteios.",18)
 if not profile.error_message.is_empty():
  line(root,profile.error_message)
 action(root,"Voltar aos campeoes",show_selection)
 for id in Catalog.DATA:
  var owned: int = int(profile.data.collection.get(id,0))
  var row = VBoxContainer.new()
  root.add_child(row)
  line(row,card_summary(id),20)
  line(row,base_description(id),16)
  action(row,"Comprar por %d ouro | %d/%d copias" % [Catalog.price(id),owned,Catalog.copy_limit(id)],purchase_card.bind(id),owned>=Catalog.copy_limit(id) or int(profile.data.gold)<Catalog.price(id))
 action(root,"Voltar aos campeoes",show_selection)

func purchase_card(id: String) -> void:
 clear()
 line(root,"Comprar "+str(Catalog.DATA[id].name)+"?",30)
 line(root,"%d ouro | Saldo: %d" % [Catalog.price(id),profile.data.gold])
 line(root,base_description(id))
 action(root,"Confirmar compra",finish_purchase.bind(id))
 action(root,"Cancelar",show_shop)

func finish_purchase(id: String) -> void:
 profile.buy_card(id)
 show_shop()

func open_deck_editor(slot: int) -> void:
 if slot<0 or slot>=2 or profile.data.slots[slot].is_empty():
  return
 editor_slot = slot
 var entry: Dictionary = profile.data.slots[slot]
 editor_identity = entry.id
 draft_deck = entry.deck.duplicate()
 show_deck_editor()

func show_deck_editor() -> void:
 if editor_slot<0 or editor_slot>=2:
  show_selection()
  return
 var entry: Dictionary = profile.data.slots[editor_slot]
 if entry.is_empty() or entry.id!=editor_identity:
  show_selection()
  return
 clear()
 line(root,"BARALHO | "+str(Champions.CLASS_NAMES[entry["class"]]),30)
 var attacks: int = 0
 for id in draft_deck:
  if Catalog.DATA[id].type!="reaction":
   attacks += 1
 line(root,"%d/20 cartas | %d ataques (min. 6)" % [draft_deck.size(),attacks],22)
 line(root,"Remova e adicione copias. O baralho anterior permanece ate salvar.",18)
 if not profile.error_message.is_empty():
  line(root,profile.error_message)
 var controls = HBoxContainer.new()
 root.add_child(controls)
 action(controls,"Salvar baralho",commit_deck,not Catalog.valid_deck(draft_deck,entry["class"],profile.data.collection))
 action(controls,"Descartar alteracoes",show_selection)
 line(root,"CARTAS DO BARALHO",24)
 for id in Catalog.DATA:
  var count: int = draft_deck.count(id)
  if count==0:
   continue
  action(root,"Remover 1 | %s x%d" % [Catalog.DATA[id].name,count],remove_draft.bind(id))
 line(root,"COLECAO DISPONIVEL",24)
 for id in Catalog.DATA:
  if not Catalog.allowed(id,entry["class"]) or not profile.data.collection.has(id):
   continue
  var owned: int = int(profile.data.collection[id])
  var used: int = draft_deck.count(id)
  line(root,card_summary(id),18)
  line(root,base_description(id),16)
  action(root,"Adicionar | %d/%d em uso" % [used,owned],add_draft.bind(id),draft_deck.size()>=Catalog.DECK_SIZE or used>=mini(owned,Catalog.copy_limit(id)))
 action(root,"Voltar sem salvar",show_selection)

func remove_draft(id: String) -> void:
 draft_deck.erase(id)
 show_deck_editor()

func add_draft(id: String) -> void:
 if editor_slot<0 or editor_slot>=2 or draft_deck.size()>=Catalog.DECK_SIZE:
  return
 var entry: Dictionary = profile.data.slots[editor_slot]
 if entry.is_empty() or entry.id!=editor_identity or not Catalog.allowed(id,entry["class"]):
  return
 if draft_deck.count(id)>=mini(int(profile.data.collection.get(id,0)),Catalog.copy_limit(id)):
  return
 draft_deck.append(id)
 show_deck_editor()

func commit_deck() -> void:
 if profile.save_deck(editor_slot,editor_identity,draft_deck):
  show_selection()
 else:
  show_deck_editor()
