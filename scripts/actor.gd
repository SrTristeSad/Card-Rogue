extends AnimatedSprite2D
# As folhas originais tem quadros quadrados e um ponto de ancoragem constante.
var dying = false
func configure(id: String, flipped: bool) -> void:
 var frames = SpriteFrames.new()
 frames.remove_animation("default")
 for anim in ["idle","attack","special","hurt","death"]:
  var sheet = load("res://assets/actors/%s/%s.png" % [id, anim]) as Texture2D
  var side = sheet.get_height()
  frames.add_animation(anim)
  frames.set_animation_speed(anim, 9.0 if anim == "idle" else 13.0)
  frames.set_animation_loop(anim, anim == "idle")
  for i in range(int(sheet.get_width() / side)):
   var atlas = AtlasTexture.new()
   atlas.atlas = sheet
   atlas.region = Rect2(i * side, 0, side, side)
   frames.add_frame(anim, atlas)
 sprite_frames = frames
 flip_h = flipped
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 var factor = 4.0 if id == "warrior" else (3.4 if id == "wizard" else 7.0)
 scale = Vector2.ONE * factor
 var base = 101.0 if id == "warrior" else (100.0 if id == "wizard" else 59.0)
 var size_px = 162.0 if id == "warrior" else (150.0 if id == "wizard" else 100.0)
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
