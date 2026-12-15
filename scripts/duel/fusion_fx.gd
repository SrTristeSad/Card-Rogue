extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")

# A apresentacao deriva do resultado real; nao consulta o estado oculto nem o RNG.
static func profile(first: String,second: String) -> Dictionary:
 var card: Dictionary = Catalog.fuse_cards(first,second)
 if card.is_empty():
  return {}
 if card.type=="action":
  return {"kind":"support","impact":"heal","color":Color("7cc8b0"),"shape":"plus"}
 if card.type=="reaction":
  return {"kind":"trap","impact":"shield","color":Color("ad94dc"),"shape":"shield"}
 var statuses: Array = Catalog.attack_statuses(card)
 var impact: String = ""
 for id in ["burn","poison","bleed"]:
  for effect in statuses:
   if str(effect.id)==id and impact.is_empty():
    impact = "fire" if id=="burn" else id
 var ids: Array = [first,second]
 var ranged: bool = false
 var heavy: bool = false
 for id in ids:
  ranged = ranged or str(id).begins_with("hunter_") or id=="venom_dart"
  heavy = heavy or id in ["heavy","shield_break","warrior_crush","warrior_hammerfall","warrior_breaker","warrior_iron_finish","warrior_iron_march","warrior_rend_guard","open_path"]
 var kind: String = "magic" if card.school=="magic" else ("arrow" if ranged else ("heavy" if heavy else "combo"))
 if impact.is_empty():
  if "fire" in ids or "mage_emberstorm" in ids or "flame_enchantment" in ids:
   impact = "fire"
  elif "arcane_barrage" in ids or "mage_affliction" in ids:
   impact = "lightning"
  elif kind=="magic":
   impact = "arcane"
  elif kind=="arrow":
   impact = "arrow"
  elif kind=="heavy":
   impact = "heavy"
  else:
   impact = "slash"
 var colors: Dictionary = {"fire":Color("eea15d"),"poison":Color("9bc980"),"bleed":Color("d38698"),"lightning":Color("92bfdf"),"arcane":Color("b0a0d7"),"arrow":Color("e2c994"),"heavy":Color("dcb879"),"slash":Color("dcb879")}
 return {"kind":kind,"impact":impact,"color":colors[impact],"shape":"diamond"}

static func rectangle(parent: Node,rect: Rect2,color: Color) -> void:
 var polygon = Polygon2D.new()
 polygon.polygon = PackedVector2Array([rect.position,Vector2(rect.end.x,rect.position.y),rect.end,Vector2(rect.position.x,rect.end.y)])
 polygon.color = color
 parent.add_child(polygon)

static func outline(parent: Node,points: PackedVector2Array,color: Color,width: float) -> Line2D:
 var stroke = Line2D.new()
 stroke.points = points
 stroke.width = width
 stroke.default_color = color
 stroke.antialiased = true
 parent.add_child(stroke)
 return stroke

static func caption(parent: Node,node_name: String,value: String,position: Vector2,width: float,font_size: int,color: Color) -> Label:
 var label = Label.new()
 label.name = node_name
 label.text = value
 label.position = position
 label.size = Vector2(width,24)
 label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 label.clip_text = true
 label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
 label.mouse_filter = Control.MOUSE_FILTER_IGNORE
 label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color)
 parent.add_child(label)
 return label

static func ingredient(parent: Node,node_name: String,texture: Texture2D,position: Vector2,tint: Color) -> Node2D:
 var tile = Node2D.new()
 tile.name = node_name
 tile.position = position
 parent.add_child(tile)
 rectangle(tile,Rect2(-25,-31,50,62),Color("263040"))
 outline(tile,PackedVector2Array([Vector2(-25,-31),Vector2(25,-31),Vector2(25,31),Vector2(-25,31),Vector2(-25,-31)]),tint,2.0)
 if texture!=null and texture.get_size().length()>0.0:
  var icon = Sprite2D.new()
  icon.texture = texture
  icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
  icon.scale = Vector2.ONE*minf(38.0/texture.get_width(),48.0/texture.get_height())
  tile.add_child(icon)
 else:
  outline(tile,PackedVector2Array([Vector2(-10,0),Vector2(0,-12),Vector2(10,0),Vector2(0,12),Vector2(-10,0)]),tint,2.0)
 return tile

static func make_stage(first: String,second: String,first_texture: Texture2D,second_texture: Texture2D,side: int) -> Node2D:
 var card: Dictionary = Catalog.fuse_cards(first,second)
 var style: Dictionary = profile(first,second)
 var stage = Node2D.new()
 stage.name = "FusionReveal"
 stage.z_index = 8
 if card.is_empty():
  return stage
 var tint: Color = style.color
 rectangle(stage,Rect2(-195,-71,390,142),Color(0.055,0.075,0.11,0.96))
 outline(stage,PackedVector2Array([Vector2(-195,-71),Vector2(195,-71),Vector2(195,71),Vector2(-195,71),Vector2(-195,-71)]),Color(tint.r,tint.g,tint.b,0.8),1.5)
 caption(stage,"Title",("VOCE" if side==0 else "INIMIGO")+(" | "+str(card.name).to_upper() if not str(card.get("activation","")).is_empty() else " | FUSAO "+Catalog.fusion_kind(card)),Vector2(-190,-70),380,15,tint)
 ingredient(stage,"BaseCard",first_texture,Vector2(-93,-4),tint)
 ingredient(stage,"MaterialCard",second_texture,Vector2(93,-4),tint)
 if not str(card.get("activation","")).is_empty():
  ingredient(stage,"ActivationCard",load("res://assets/cards/portrait_combo.png") as Texture2D,Vector2(0,-4),Color("78c9f4"))
 caption(stage,"Ingredients",(str(card.name)+" + " if not str(card.get("activation","")).is_empty() else "")+str(Catalog.DATA[first].name)+" + "+str(Catalog.DATA[second].name),Vector2(-190,40),380,13,Color("dbe0e9"))
 var glyph = Node2D.new()
 glyph.name = "ResultGlyph"
 glyph.position = Vector2(0,-7)
 glyph.modulate.a = 0.0
 glyph.scale = Vector2.ONE*0.7
 stage.add_child(glyph)
 var ring: PackedVector2Array = []
 for i in range(33):
  ring.append(Vector2.from_angle(TAU*float(i)/32.0)*29.0)
 outline(glyph,ring,Color(tint.r,tint.g,tint.b,0.5),1.5)
 match str(style.shape):
  "plus":
   outline(glyph,PackedVector2Array([Vector2(-15,0),Vector2(15,0)]),tint,5.0)
   outline(glyph,PackedVector2Array([Vector2(0,-15),Vector2(0,15)]),tint,5.0)
  "shield":
   outline(glyph,PackedVector2Array([Vector2(-17,-15),Vector2(17,-15),Vector2(14,5),Vector2(0,19),Vector2(-14,5),Vector2(-17,-15)]),tint,3.0)
  _:
   outline(glyph,PackedVector2Array([Vector2(0,-20),Vector2(12,0),Vector2(0,20),Vector2(-12,0),Vector2(0,-20)]),tint,3.0)
   outline(glyph,PackedVector2Array([Vector2(-21,8),Vector2(21,-8)]),tint,2.0)
 for i in range(8):
  var direction: Vector2 = Vector2.from_angle(TAU*float(i)/8.0)
  outline(glyph,PackedVector2Array([direction*34.0,direction*39.0]),Color(tint.r,tint.g,tint.b,0.7),1.5)
 var result: Label = caption(stage,"Result",str(card.name),Vector2(-190,27),380,17,tint)
 result.modulate.a = 0.0
 var cost: Label = caption(stage,"Cost","%d EN | %s" % [card.cost,Catalog.effect_text(card)],Vector2(-190,48),380,12,Color("dbe0e9"))
 cost.modulate.a = 0.0
 return stage
