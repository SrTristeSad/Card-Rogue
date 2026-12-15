extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const FACE_SIZE = Vector2(140,176)
const PACK_ART = "res://assets/duel/card_art/"
const PACK_SCENES = "res://assets/duel/card_scenes/"
const FRAME_NAMES = {"attack":"silver","combo":"gold","action":"green","reaction":"purple"}
const ORIGINAL_PORTRAITS = {"attack":"portrait_strike","combo":"portrait_combo","shield":"portrait_guard","counter":"portrait_heavy","heal":"portrait_heal","cancel":"portrait_quick","energy":"portrait_draw","drain_energy":"portrait_draw","draw":"portrait_draw","focus":"portrait_fortify","cleanse":"portrait_heal","dispel":"portrait_quick","weaken":"portrait_guard","regen":"portrait_heal","sacrifice":"portrait_heal","fusion":"portrait_combo"}
# Cartas usam os mesmos dados em combate, loja e inspecao.
const PALETTES = {
 "attack":{"edge":"c6d3e1","paper":"252d3a","band":"354153"},
 "combo":{"edge":"e5be76","paper":"39312a","band":"54442d"},
 "action":{"edge":"83cdb4","paper":"243c37","band":"2e4d45"},
 "reaction":{"edge":"b39bdc","paper":"322b45","band":"463754"}
}
const RARITIES = {"common":"a4aebb","uncommon":"78b99b","rare":"7ca9e5","epic":"b391e0","legendary":"e9c16e"}
const SHORT_RARITY = {"common":"COM","uncommon":"INC","rare":"RAR","epic":"EPI","legendary":"LEN"}
const TRIGGERS = {"attack":"ATAQUE","heavy":"PESADO","light":"LEVE","magic":"MAGIA","physical":"FISICO","combo":"COMBO","low_hp":"HP <= 1/3"}

static func palette(card: Dictionary) -> Dictionary:
 if card.get("fusion_activator",false):
  return PALETTES.combo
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

# Original composite artwork is used for full card faces only.
# Public event icons retain their own source art.
static func scene_texture(id: String) -> Texture2D:
 var path: String = PACK_SCENES+id+".png"
 if ResourceLoader.exists(path):
  return load(path) as Texture2D
 return null

# Shared asset resolver for hand, inspection, market, grimoire and playback.
# The optional local pack supplies one named source PNG per catalog entry.
static func art_path(id: String,card: Dictionary) -> String:
 for path in [PACK_ART+id+".png","res://assets/duel/icons/"+id+".png"]:
  if ResourceLoader.exists(path):
   return path
 var key: String = str(card.get("effect",card.type))
 if card.type=="attack" and int(card.level)>=2:
  return "res://assets/cards/portrait_heavy.png"
 return "res://assets/cards/"+str(ORIGINAL_PORTRAITS.get(key,"portrait_strike"))+".png"

static func frame_path(card: Dictionary) -> String:
 var kind: String = "combo" if card.get("fusion_activator",false) else str(card.type)
 return "res://assets/cards/"+str(FRAME_NAMES.get(kind,"silver"))+".png"

static func display_cost(card: Dictionary) -> int:
 if card.get("fusion_activator",false):
  var materials: Array = card.fusion_materials
  return int(Catalog.DATA[materials[0]].cost)+int(Catalog.DATA[materials[1]].cost)
 return int(card.cost)

static func texture_at(parent: Control,node_name: String,texture: Texture2D,rect: Rect2,pixel: bool = false,keep_aspect: bool = false) -> TextureRect:
 var item = TextureRect.new()
 item.name = node_name
 item.texture = texture
 item.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if pixel else CanvasItem.TEXTURE_FILTER_LINEAR
 item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 item.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if keep_aspect else TextureRect.STRETCH_SCALE
 item.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(item)
 item.position = rect.position
 item.size = rect.size
 return item

static func primary(card: Dictionary) -> String:
 if card.get("fusion_activator",false):
  var materials: Array = card.fusion_materials
  return primary(Catalog.fuse_cards(str(materials[0]),str(materials[1])))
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

# Geometria fixa de 140x176: o conteudo nao impõe tamanho ao HBox da mao.
# Todos os filhos ignoram o mouse; a carta continua um unico alvo de toque.
static func make_face(parent: Control,id: String,card: Dictionary,texture: Texture2D,index: int,can_fuse: bool,normal_legal: bool,interactive: bool = true) -> Control:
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
 # Use the original Mechanized Magic frame and energy ribbon.
 texture_at(face,"OriginalFrame",load(frame_path(card)) as Texture2D,Rect2(Vector2.ZERO,FACE_SIZE))
 block(face,Rect2(8,5,124,19),Color("202b37"))
 label(face,"Index",str(index+1) if interactive else "",Rect2(8,5,16,19),10,Color("c4ccd5"))
 label(face,"Type",category(card),Rect2(24,5,66,19),11,edge)
 texture_at(face,"EnergyRibbon",load("res://assets/cards/energy.png") as Texture2D,Rect2(91,4,41,21))
 label(face,"Energy","%d EN" % display_cost(card),Rect2(91,4,41,21),13,Color("fff4d9"))
 block(face,Rect2(8,25,124,26),Color("222b36"))
 label(face,"Name",str(card.name),Rect2(9,25,122,26),13,Color("fff5df"),true)
 var art_bg: ColorRect = block(face,Rect2(8,52,124,63),Color("19222d"))
 var composed: Texture2D = scene_texture(id)
 var art_rect: Rect2 = Rect2(8,52,124,63) if composed!=null else Rect2(37,52,66,63)
 var icon: TextureRect = texture_at(face,"Art",composed if composed!=null else texture,art_rect,true,true)
 var level_label: Label = label(face,"Level","NV %d" % int(card.level),Rect2(9,76,29,16),10,Color("d6dce4"))
 var rarity_label: Label = label(face,"Rarity",str(SHORT_RARITY[rarity]),Rect2(103,76,28,16),10,rare_color)
 var separator: ColorRect = block(face,Rect2(8,115,124,1),rare_color)
 var detail_bg: ColorRect = block(face,Rect2(8,116,124,52),Color("222b36"))
 var main: Label = label(face,"Main",primary(card),Rect2(8,116,124,19),13,edge)
 var detail: Label = label(face,"Detail",secondary(card),Rect2(8,135,124,16),10,Color("d7dfeb"))
 var footer_color: Color = Color("f1d397") if can_fuse else (Color("a9d9ba") if normal_legal else Color("b6c0ce"))
 var footer_bg: ColorRect = block(face,Rect2(8,151,124,17),Color(style.band))
 var footer: Label = label(face,"Footer",("FUSAO DISPONIVEL" if can_fuse else ("USAR / VER" if normal_legal else "BLOQUEADA / VER")) if interactive else "VER EFEITO",Rect2(8,151,124,17),11,footer_color)
 # Font metrics can vary on desktop/mobile. Keep labels and art inside frame.
 footer.size.y = maxf(17.0,footer.get_combined_minimum_size().y)
 footer.position.y = 169.0-footer.size.y
 footer_bg.position.y = footer.position.y
 footer_bg.size.y = footer.size.y
 detail.position.y = footer.position.y-detail.size.y-1.0
 main.position.y = detail.position.y-main.size.y-1.0
 separator.position.y = main.position.y-2.0
 var art_top: float = maxf(52.0,face.get_node("Name").get_rect().end.y+1.0)
 var art_height: float = maxf(1.0,separator.position.y-art_top-1.0)
 art_bg.position.y = art_top
 art_bg.size.y = art_height
 icon.position.y = art_top
 icon.size.y = art_height
 detail_bg.position.y = main.position.y
 detail_bg.size.y = 169.0-main.position.y
 if composed!=null:
  level_label.add_theme_color_override("font_outline_color",Color("121823"))
  level_label.add_theme_constant_override("outline_size",3)
  rarity_label.add_theme_color_override("font_outline_color",Color("121823"))
  rarity_label.add_theme_constant_override("outline_size",3)
  level_label.position.y = art_top+maxf(0.0,art_height-level_label.size.y)
  rarity_label.position.y = art_top+maxf(0.0,art_height-rarity_label.size.y)
 else:
  level_label.position.y = art_top+maxf(0.0,(art_height-level_label.size.y)*0.5)
  rarity_label.position.y = art_top+maxf(0.0,(art_height-rarity_label.size.y)*0.5)
 return face
