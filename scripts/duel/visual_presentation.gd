extends RefCounted
# Visual-only routing; never modifies the engine or reveals hidden cards.
static func flight(kind: String, impact: String) -> String:
 if kind=="arrow":
  return "flight_poison" if impact=="poison" else "flight_arrow"
 match impact:
  "fire": return "flight_fire"
  "lightning": return "flight_lightning"
  "poison": return "flight_poison"
 return "flight_arcane"

static func cast(kind: String, impact: String) -> String:
 if kind=="arrow":
  return "cast_arrow"
 match impact:
  "fire": return "cast_fire"
  "lightning": return "cast_lightning"
  "poison": return "cast_poison"
 return "cast_arcane"

static func swing(kind: String, fused: bool) -> String:
 if fused or kind=="combo":
  return "swing_fusion"
 if kind=="heavy":
  return "swing_heavy"
 return "swing_quick"

# Original Mechanized Magic PNGs, optional local assets.
# Keep the previous layout metrics and a safe built-in style when absent.
static func skin(name: String, fallback: StyleBoxFlat, tint: Color = Color.WHITE) -> StyleBox:
 var path: String = "res://assets/duel/hud/"+name+".png"
 if not ResourceLoader.exists(path):
  return fallback
 var texture = load(path) as Texture2D
 if texture==null:
  return fallback
 var box = StyleBoxTexture.new()
 box.texture = texture
 box.modulate_color = tint
 for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:
  box.set_texture_margin(side,10.0)
  box.set_content_margin(side,fallback.get_content_margin(side))
 return box

# Optional original portrait crops; fallback to the original idle sheet.
static func portrait(id: String) -> Texture2D:
 var path: String = "res://assets/duel/hud/portrait_"+id+".png"
 if ResourceLoader.exists(path):
  return load(path) as Texture2D
 var source: String = "res://assets/actors/"+id+"/idle.png"
 if not ResourceLoader.exists(source):
  return null
 var sheet: Texture2D = load(source) as Texture2D
 if sheet==null or sheet.get_height()<=0 or sheet.get_width()<sheet.get_height():
  return null
 var cell: int = sheet.get_height()
 var atlas = AtlasTexture.new()
 atlas.atlas = sheet
 atlas.region = Rect2(0,0,cell,cell)
 return atlas
