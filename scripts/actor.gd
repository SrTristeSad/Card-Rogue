extends AnimatedSprite2D
# As folhas originais tem quadros quadrados e um ponto de ancoragem constante.
var dying = false
static var frames_cache: Dictionary = {}
const FALLBACK_PROFILES = {"hunter":{"scale":2.65,"idle":7,"attack":13,"special":12,"hurt":12,"death":8},"samurai":{"scale":2.7,"idle":6,"attack":17,"special":15,"hurt":13,"death":9},"eye":{"scale":2.55,"idle":8,"attack":11,"special":10,"hurt":12,"death":8},"goblin":{"scale":2.55,"idle":9,"attack":16,"special":14,"hurt":14,"death":10},"mushroom":{"scale":2.6,"idle":5,"attack":10,"special":9,"hurt":10,"death":7},"skeleton":{"scale":2.65,"idle":7,"attack":13,"special":12,"hurt":13,"death":9}}
const ANIMATIONS = ["idle","attack","special","hurt","death"]

static func source_kind(id: String) -> String:
 if ResourceLoader.exists("res://assets/actors/"+id+"/idle.png"):
  return "original"
 if FALLBACK_PROFILES.has(id) and ResourceLoader.exists("res://assets/duel/actor_fallbacks/"+id+"/idle.svg"):
  return "vector"
 return "missing"

static func sheet_path(id: String,anim: String,kind: String) -> String:
 if kind=="vector":
  return "res://assets/duel/actor_fallbacks/%s/%s.svg" % [id,anim]
 return "res://assets/actors/%s/%s.png" % [id,anim]

func configure(id: String, flipped: bool) -> void:
 var kind: String = source_kind(id)
 var cache_id: String = id+"|"+kind
 var frames: SpriteFrames
 if frames_cache.has(cache_id):
  frames = frames_cache[cache_id]
 else:
  frames = SpriteFrames.new()
  frames.remove_animation("default")
  for anim in ANIMATIONS:
   var path: String = sheet_path(id,anim,kind)
   var sheet: Texture2D
   if ResourceLoader.exists(path):
    sheet = load(path) as Texture2D
   if sheet == null or sheet.get_height()<=0 or sheet.get_width()<sheet.get_height():
    push_warning("Sprite ausente ou invalido: "+path)
    var idle_path: String = sheet_path(id,"idle",kind)
    if ResourceLoader.exists(idle_path):
     sheet = load(idle_path) as Texture2D
   if sheet == null or sheet.get_height()<=0 or sheet.get_width()<sheet.get_height():
    var fallback: Image = Image.create(32,32,false,Image.FORMAT_RGBA8)
    fallback.fill(Color("d18f83"))
    sheet = ImageTexture.create_from_image(fallback)
   var side: int = sheet.get_height()
   frames.add_animation(anim)
   var speed: float = float(FALLBACK_PROFILES[id][anim]) if kind=="vector" else (9.0 if anim=="idle" else 13.0)
   frames.set_animation_speed(anim,speed)
   frames.set_animation_loop(anim,anim=="idle")
   for i in range(int(sheet.get_width()/side)):
    var atlas = AtlasTexture.new()
    atlas.atlas = sheet
    atlas.region = Rect2(i*side,0,side,side)
    frames.add_frame(anim,atlas)
  frames_cache[cache_id] = frames
 sprite_frames = frames
 flip_h = flipped
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 var factor = 4.0 if id == "warrior" else (3.4 if id == "wizard" else 7.0)
 var extras: Dictionary = {"hunter":[4.0,97.0,150.0],"samurai":[3.1,128.0,200.0],"eye":[4.2,101.0,150.0],"goblin":[4.5,101.0,150.0],"mushroom":[4.5,101.0,150.0],"skeleton":[3.5,101.0,150.0]}
 if extras.has(id):
  factor = float(extras[id][0])
 scale = Vector2.ONE * factor
 var base = 101.0 if id == "warrior" else (100.0 if id == "wizard" else 59.0)
 var size_px = 162.0 if id == "warrior" else (150.0 if id == "wizard" else 100.0)
 if extras.has(id):
  base = float(extras[id][1])
  size_px = float(extras[id][2])
 if kind=="vector":
  scale = Vector2.ONE*float(FALLBACK_PROFILES[id].scale)
  size_px = 96.0
  base = 84.0
 offset = Vector2(0, size_px / 2.0 - base)
 dying = false
 if not animation_finished.is_connected(_on_animation_finished):
  animation_finished.connect(_on_animation_finished)
 play("idle")
func act(anim: String) -> void:
 if dying:
  return
 if anim == "death":
  dying = true
 play(anim)

func _on_animation_finished() -> void:
 if not dying:
  play("idle")
