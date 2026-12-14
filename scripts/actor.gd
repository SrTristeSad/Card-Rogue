extends AnimatedSprite2D
# As folhas originais tem quadros quadrados e um ponto de ancoragem constante.
var dying = false
static var frames_cache: Dictionary = {}
func configure(id: String, flipped: bool) -> void:
 var frames: SpriteFrames
 if frames_cache.has(id):
  frames = frames_cache[id]
 else:
  frames = SpriteFrames.new()
  frames.remove_animation("default")
  for anim in ["idle","attack","special","hurt","death"]:
   var path: String = "res://assets/actors/%s/%s.png" % [id,anim]
   var sheet: Texture2D
   if ResourceLoader.exists(path):
    sheet = load(path) as Texture2D
   if sheet == null or sheet.get_height()<=0 or sheet.get_width()<sheet.get_height():
    push_warning("Sprite ausente ou invalido: "+path)
    var idle_path: String = "res://assets/actors/%s/idle.png" % id
    if ResourceLoader.exists(idle_path):
     sheet = load(idle_path) as Texture2D
   if sheet == null or sheet.get_height()<=0 or sheet.get_width()<sheet.get_height():
    var fallback: Image = Image.create(32,32,false,Image.FORMAT_RGBA8)
    fallback.fill(Color("d18f83"))
    sheet = ImageTexture.create_from_image(fallback)
   var side: int = sheet.get_height()
   frames.add_animation(anim)
   frames.set_animation_speed(anim,9.0 if anim=="idle" else 13.0)
   frames.set_animation_loop(anim,anim=="idle")
   for i in range(int(sheet.get_width()/side)):
    var atlas = AtlasTexture.new()
    atlas.atlas = sheet
    atlas.region = Rect2(i*side,0,side,side)
    frames.add_frame(anim,atlas)
  frames_cache[id] = frames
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
