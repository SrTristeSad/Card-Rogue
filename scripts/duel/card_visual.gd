extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
# Cartas usam os mesmos dados em combate, loja e inspecao.
const PALETTES = {
 "attack":{"edge":"d98c78","paper":"35282e","band":"4a3035"},
 "combo":{"edge":"e5be76","paper":"39312a","band":"54442d"},
 "action":{"edge":"83cdb4","paper":"243c37","band":"2e4d45"},
 "reaction":{"edge":"b39bdc","paper":"322b45","band":"463754"}
}
const RARITIES = {"common":"a4aebb","uncommon":"78b99b","rare":"7ca9e5","epic":"b391e0","legendary":"e9c16e"}
const SHORT_RARITY = {"common":"COM","uncommon":"INC","rare":"RAR","epic":"EPI","legendary":"LEN"}
const TRIGGERS = {"attack":"ATAQUE","heavy":"PESADO","light":"LEVE","magic":"MAGIA","physical":"FISICO","combo":"COMBO","low_hp":"HP <= 1/3"}

static func palette(card: Dictionary) -> Dictionary:
 if card.get("fusion_activator",false):
  return {"edge":"78c9f4","paper":"203249","band":"284968"}
 return PALETTES.get(str(card.type),PALETTES.attack)

static func color(card: Dictionary) -> Color:
 return Color(palette(card).edge)

static func category(card: Dictionary) -> String:
 if card.get("fusion_activator",false):
  return "FUSÃO"
 return str({"attack":"ATAQUE","combo":"COMBO","action":"ACAO","reaction":"ARMADILHA"}.get(card.type,"CARTA"))

static func symbol_key(id: String,card: Dictionary) -> String:
 if Catalog.is_fusion_activator(id):
  return "combo"
 if id=="flame_enchantment":
  return "fire"
 if card.type=="action" or card.type=="reaction":
  return str(card.effect)
 if card.has("status"):
  return "fire" if card.status=="burn" else str(card.status)
 if id.begins_with("hunter_") or id=="venom_dart":
  return "arrow"
 if id in ["arcane_barrage","mage_affliction"]:
  return "lightning"
 if card.school=="magic":
  return "magic"
 if card.type=="combo":
  return "combo"
 if int(card.get("lifesteal",0))>0:
  return "bleed"
 return "heavy" if int(card.level)>=2 else "strike"

static func symbol_path(id: String,card: Dictionary) -> String:
 return "res://assets/duel/card_symbols/"+symbol_key(id,card)+".svg"

static func primary(card: Dictionary) -> String:
 if card.get("fusion_activator",false):
  var materials: Array = card.fusion_materials
  return "%d EN TOTAL" % (int(Catalog.DATA[materials[0]].cost)+int(Catalog.DATA[materials[1]].cost))
 if Catalog.is_offensive(card):
  var damage: int = 0
  for hit in card.hits:
   damage += int(hit)
  return ("BASE %d DANO" if card.has("combo_parts") else "DANO %d") % damage
 if card.has("fusion_effects"):
  return Catalog.effect_text(card)
 var value: int = int(card.value)
 match str(card.effect):
  "shield": return "BLOQUEIO %d" % value
  "counter": return "CONTRA %d" % value
  "heal": return "CURA %d HP" % value
  "cancel": return "CANCELA ATAQUE"
  "energy": return "+%d ENERGIA" % value
  "drain_energy": return "-%d EN INIM." % value
  "draw": return "COMPRA %d" % value
  "focus": return "+%d DANO" % value
  "cleanse": return "REMOVE %d EFEITO(S)" % value
  "dispel": return "DESARMA %d" % value
  "weaken": return "-%d DANO INIM." % value
  "sacrifice": return "+%d EN" % value
  "regen": return "+%d HP/TURNO" % value
 return Catalog.effect_text(card)

static func secondary(card: Dictionary) -> String:
 if card.get("fusion_activator",false):
  return "REQUER 2 MATERIAIS"
 if card.type=="reaction":
  return "%s | %s" % [TRIGGERS.get(str(card.trigger),str(card.trigger)),("ATE ATIVAR" if int(card.duration)==0 else "%d T" % int(card.duration))]
 if card.type=="action":
  if card.effect=="sacrifice":
   return "CUSTA %d HP" % int(card.hp_cost)
  if card.effect=="regen":
   return "%d TURNOS" % int(card.ticks)
  return "SUPORTE IMEDIATO"
 if card.has("combo_parts"):
  return "REQUER MATERIAL"
 if card.has("status"):
  return "%s %dx%d" % [str(Catalog.STATUS_NAMES[card.status]).to_upper(),card.tick_damage,card.ticks]
 if int(card.get("pierce",0))>0:
  return "PENETRA %d" % int(card.pierce)
 if int(card.get("lifesteal",0))>0:
  return "CURA %d%% DO DANO" % int(card.lifesteal)
 if int(card.get("execute_bonus",0))>0:
  return "+%d SE HP BAIXO" % int(card.execute_bonus)
 if int(card.get("status_bonus",0))>0:
  return "+%d ALVO AFETADO" % int(card.status_bonus)
 if int(card.get("energy_on_hit",0))>0:
  return "+%d EN AO ACERTAR" % int(card.energy_on_hit)
 if int(card.get("rupture",0))>0:
  return "DESARMA %d" % int(card.rupture)
 return "MAGICO" if card.school=="magic" else "FISICO"

static func block(parent: Control,rect: Rect2,tint: Color) -> ColorRect:
 var item = ColorRect.new()
 item.color = tint
 item.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(item)
 item.position = rect.position
 item.size = rect.size
 return item

static func label(parent: Control,node_name: String,value: String,rect: Rect2,font_size: int,tint: Color,wrap: bool = false) -> Label:
 var item = Label.new()
 item.name = node_name
 item.text = value
 item.clip_text = true
 item.clip_contents = true
 item.mouse_filter = Control.MOUSE_FILTER_IGNORE
 item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
 item.max_lines_visible = 2 if wrap else 1
 item.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
 item.add_theme_font_size_override("font_size",font_size)
 item.add_theme_constant_override("line_spacing",0)
 item.add_theme_color_override("font_color",tint)
 parent.add_child(item)
 item.position = rect.position
 item.size = rect.size
 return item

# Geometria fixa de 164x176: o conteudo nao impõe tamanho ao HBox da mao.
# Todos os filhos ignoram o mouse; a carta continua um unico alvo de toque.
static func make_face(parent: Control,id: String,card: Dictionary,texture: Texture2D,index: int,can_fuse: bool,normal_legal: bool) -> Control:
 var face = Control.new()
 face.name = "CardFace"
 face.mouse_filter = Control.MOUSE_FILTER_IGNORE
 face.clip_contents = true
 parent.add_child(face)
 face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var style: Dictionary = palette(card)
 var edge: Color = Color(style.edge)
 var rarity: String = str(Catalog.RARITY[id])
 var rare_color: Color = Color(RARITIES[rarity])
 block(face,Rect2(4,4,156,21),Color(style.band))
 label(face,"Index",str(index+1),Rect2(4,4,18,21),11,Color("b7bdc7"))
 label(face,"Type",category(card),Rect2(23,4,91,21),12,edge)
 block(face,Rect2(116,4,44,21),Color("17212e"))
 label(face,"Energy","%d EN" % int(card.cost),Rect2(116,4,44,21),14,Color("f5dfab"))
 label(face,"Name",str(card.name),Rect2(5,27,154,34),15,Color("f2ebdc"),true)
 var art_bg: ColorRect = block(face,Rect2(5,63,154,40),Color("19222d"))
 var icon = TextureRect.new()
 icon.name = "Art"
 icon.texture = texture
 icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
 face.add_child(icon)
 icon.position = Vector2(48,63)
 icon.size = Vector2(68,40)
 var level_label: Label = label(face,"Level","NV %d" % int(card.level),Rect2(7,74,39,18),11,Color("aeb9ca"))
 var rarity_label: Label = label(face,"Rarity",str(SHORT_RARITY[rarity]),Rect2(118,74,39,18),11,rare_color)
 var separator: ColorRect = block(face,Rect2(5,104,154,1),Color(rare_color.r,rare_color.g,rare_color.b,0.8))
 var main: Label = label(face,"Main",primary(card),Rect2(4,104,156,21),15,edge)
 var detail: Label = label(face,"Detail",secondary(card),Rect2(4,127,156,18),10,Color("c8d0dc"))
 var footer_color: Color = Color("f1d397") if can_fuse else (Color("a9d9ba") if normal_legal else Color("9ca6b5"))
 var footer_bg: ColorRect = block(face,Rect2(5,145,154,23),Color(style.band) if normal_legal or can_fuse else Color("272c35"))
 var footer: Label = label(face,"Footer","FUSAO DISPONIVEL" if can_fuse else ("USAR / VER" if normal_legal else "BLOQUEADA / VER"),Rect2(5,145,154,23),12,footer_color)
 # O minimo real do Label depende da fonte, nao apenas do tamanho solicitado.
 footer.size.y = maxf(23.0,footer.get_combined_minimum_size().y)
 footer.position.y = 169.0-footer.size.y
 footer_bg.position.y = footer.position.y
 footer_bg.size.y = footer.size.y
 detail.position.y = footer.position.y-detail.size.y-1.0
 main.position.y = detail.position.y-main.size.y-1.0
 separator.position.y = main.position.y-2.0
 var art_top: float = maxf(63.0,face.get_node("Name").get_rect().end.y+1.0)
 var art_height: float = maxf(1.0,separator.position.y-art_top-1.0)
 art_bg.position.y = art_top
 art_bg.size.y = art_height
 icon.position.y = art_top
 icon.size.y = art_height
 level_label.position.y = art_top+maxf(0.0,(art_height-level_label.size.y)*0.5)
 rarity_label.position.y = art_top+maxf(0.0,(art_height-rarity_label.size.y)*0.5)
 return face
