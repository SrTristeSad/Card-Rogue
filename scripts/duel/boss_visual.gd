extends RefCounted
const Campaign = preload("res://scripts/duel/campaign.gd")
const CRESTS = ["sino","forja","sangue","muralha","coroa","espelho","cinzas","montanha","vazio","selo"]
const EFFECT_COLORS = {"focus":Color("e6bb83"),"energy":Color("83c3ed"),"heal":Color("91c7a2"),"cleanse":Color("c6b6e7")}
const EFFECT_LABELS = {"focus":"FOCO","energy":"ENERGIA","heal":"CURA","cleanse":"PURIFICACAO"}

# A decoracao e derivada da campanha. Nao altera atributos nem condicoes do poder.
static func profile(step: int) -> Dictionary:
 if step<0 or step>=Campaign.TOTAL:
  return {}
 var rank: String = Campaign.rank(step)
 if rank=="CONFRONTO":
  return {}
 var power: Dictionary = Campaign.power(step)
 var chapter: int = Campaign.chapter(step)
 var effect: String = str(power.get("effect",""))
 return {"rank":rank,"chapter":chapter,"crest":"res://assets/duel/chapter_crests/"+str(CRESTS[chapter-1])+".svg","accent":Campaign.accent(step),"power_color":EFFECT_COLORS.get(effect,Campaign.accent(step)),"power":power,"effect_label":str(EFFECT_LABELS.get(effect,"PODER")),"radius":48.0 if rank=="CHEFE" else 35.0}

static func power_text(spec: Dictionary,used: bool) -> String:
 if spec.is_empty():
  return ""
 return "PODER: "+("USADO" if used else "DISPONIVEL")

static func power_hint(spec: Dictionary,used: bool) -> String:
 return Campaign.power_description(spec)+("\nJa utilizado neste duelo." if used else "\nAinda disponivel neste duelo.")

static func ellipse_points(radius: float,height: float) -> PackedVector2Array:
 var points: PackedVector2Array = []
 for i in range(41):
  var angle: float = TAU*float(i)/40.0
  points.append(Vector2(cos(angle)*radius,sin(angle)*height))
 return points

static func stroke(parent: Node,points: PackedVector2Array,tint: Color,width: float) -> Line2D:
 var line = Line2D.new()
 line.points = points
 line.width = width
 line.default_color = tint
 line.antialiased = true
 parent.add_child(line)
 return line

# Selos no piso acompanham o ator sem cobrir a silhueta nem roubar o toque.
static func decorate(actor: AnimatedSprite2D,step: int) -> Node2D:
 var spec: Dictionary = profile(step)
 if spec.is_empty():
  return null
 var seal = Node2D.new()
 seal.name = "BossSeal"
 seal.show_behind_parent = true
 seal.scale = Vector2(1.0/maxf(absf(actor.scale.x),0.01),1.0/maxf(absf(actor.scale.y),0.01))
 actor.add_child(seal)
 var radius: float = float(spec.radius)
 var tint: Color = spec.accent
 var power: Color = spec.power_color
 stroke(seal,ellipse_points(radius,10.0),Color(tint.r,tint.g,tint.b,0.8),2.0)
 if spec.rank=="CHEFE":
  stroke(seal,ellipse_points(radius+7.0,14.0),Color(tint.r,tint.g,tint.b,0.48),1.3)
 var marks = Node2D.new()
 marks.name = "PowerMarks"
 seal.add_child(marks)
 for direction in [-1.0,1.0]:
  var x: float = radius*float(direction)
  stroke(marks,PackedVector2Array([Vector2(x-4,-2),Vector2(x,-8),Vector2(x+4,-2),Vector2(x,4),Vector2(x-4,-2)]),power,2.0)
 return seal

static func set_consumed(seal: Node2D,used: bool) -> void:
 if not is_instance_valid(seal):
  return
 var marks: Node2D = seal.get_node_or_null("PowerMarks")
 if is_instance_valid(marks):
  marks.modulate.a = 0.24 if used else 1.0

static func threshold(bar: ProgressBar,tint: Color) -> ColorRect:
 var marker = ColorRect.new()
 marker.name = "PowerThreshold"
 marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
 marker.color = tint
 bar.add_child(marker)
 # O ProgressBar pode reordenar anchors quando o tamanho ainda e zero.
 # Calcule a posicao real e atualize a cada redimensionamento.
 bar.resized.connect(place_threshold.bind(bar,marker))
 place_threshold(bar,marker)
 return marker

static func place_threshold(bar: ProgressBar,marker: ColorRect) -> void:
 if not is_instance_valid(bar) or not is_instance_valid(marker):
  return
 marker.position = Vector2(bar.size.x*0.5-1.0,0.0)
 marker.size = Vector2(2.0,bar.size.y)
