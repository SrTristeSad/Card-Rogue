extends RefCounted
# Sintese procedural original, mono PCM16, sem arquivos externos obrigatorios.
const RATE = 22050
const LOOP_SECONDS = 4
# [duracao, frequencia inicial, frequencia final, familia timbrica].
const CUES = {"attack":[0.18,470,160,"sweep"],"heavy":[0.29,155,48,"metal"],"arrow":[0.19,1150,390,"sweep"],"arcane":[0.31,330,720,"chime"],"fire":[0.34,170,75,"noise"],"lightning":[0.22,920,260,"metal"],"poison":[0.3,210,130,"bubble"],"bleed":[0.22,190,85,"noise"],"counter":[0.24,740,275,"metal"],"block":[0.23,520,230,"metal"],"damage":[0.17,110,54,"low"],"heal":[0.42,330,660,"chord"],"energy":[0.28,440,880,"chime"],"cleanse":[0.38,392,784,"chord"],"prepare":[0.16,340,195,"sweep"],"reaction":[0.23,290,570,"chime"],"dodge":[0.19,650,190,"sweep"],"dispel":[0.27,600,155,"metal"],"fusion_attack":[0.5,220,660,"chord"],"fusion_trap":[0.47,196,440,"chime"],"fusion_support":[0.46,294,587,"chord"],"boss":[0.56,98,196,"chord"],"draw":[0.14,430,290,"noise"],"turn":[0.13,440,520,"chime"],"victory":[0.83,392,784,"chord"],"defeat":[0.68,220,98,"chord"],"purchase":[0.18,660,880,"chime"],"critical":[0.26,580,1050,"metal"],"fatigue":[0.23,115,60,"low"],"focus":[0.26,260,520,"chime"],"combo":[0.37,220,540,"chord"]}
const AMBIENCES = ["stone","forge","arcane"]

static func attack_cue(kind: String,impact: String) -> String:
 if kind=="arrow":
  return "arrow"
 if impact in ["fire","lightning","poison","bleed","arcane"]:
  return impact
 if kind in ["heavy","counter"]:
  return kind
 return "attack"

static func reaction_cue(effect: String) -> String:
 return str({"shield":"block","counter":"counter","cancel":"dodge","energy":"energy","drain_energy":"energy","weaken":"block","heal":"reaction"}.get(effect,"reaction"))

static func fusion_cue(type: String) -> String:
 return "fusion_trap" if type=="reaction" else ("fusion_support" if type=="action" else "fusion_attack")

static func ambience_for(chapter: int) -> String:
 if chapter in [2,4,8]:
  return "forge"
 if chapter in [3,5,6,9,10]:
  return "arcane"
 return "stone"

static func pcm_stream(bytes: PackedByteArray,looped: bool = false) -> AudioStreamWAV:
 var stream = AudioStreamWAV.new()
 stream.format = AudioStreamWAV.FORMAT_16_BITS
 stream.mix_rate = RATE
 stream.stereo = false
 stream.data = bytes
 if looped:
  stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
  stream.loop_begin = 0
  stream.loop_end = bytes.size()/2
 return stream

static func cue(id: String) -> AudioStreamWAV:
 if not CUES.has(id):
  return null
 var spec: Array = CUES[id]
 var duration: float = float(spec[0])
 var start_hz: float = float(spec[1])
 var end_hz: float = float(spec[2])
 var family: String = str(spec[3])
 var count: int = roundi(duration*RATE)
 var bytes = PackedByteArray()
 bytes.resize(count*2)
 var rng = RandomNumberGenerator.new()
 rng.seed = int(id.hash())
 var filtered_noise: float = 0.0
 for i in range(count):
  var seconds: float = float(i)/RATE
  var p: float = float(i)/float(count-1)
  var angle: float = TAU*(start_hz*seconds+0.5*(end_hz-start_hz)*seconds*seconds/duration)
  filtered_noise = lerpf(filtered_noise,rng.randf_range(-1.0,1.0),0.22)
  var wave: float = 0.0
  match family:
   "sweep":
    wave = 0.35*sin(angle)+0.38*filtered_noise+0.13*sin(angle*1.51)
   "metal":
    wave = 0.34*sin(angle)+0.23*sin(angle*2.76)*exp(-4.0*p)+0.13*sin(angle*4.17)*exp(-8.0*p)+0.20*filtered_noise
   "chime":
    wave = 0.43*sin(angle)+0.17*sin(angle*2.0)*exp(-2.0*p)+0.12*sin(angle*3.01)*exp(-6.0*p)
   "chord":
    wave = 0.31*sin(angle)+0.22*sin(angle*(1.5 if id!="defeat" else 1.19))+0.12*sin(angle*2.0)
   "noise":
    wave = 0.56*filtered_noise+0.20*sin(angle)*exp(-3.0*p)
   "bubble":
    wave = 0.40*sin(angle+2.0*sin(TAU*11.0*seconds))+0.24*filtered_noise
   "low":
    wave = 0.52*sin(angle)+0.23*filtered_noise
  # Bordas a zero e pico limitado; sem impulsos secos no inicio/fim.
  var envelope: float = minf(1.0,seconds/0.012)*minf(1.0,(duration-seconds)/0.045)*pow(1.0-p,1.15)
  var value: float = clampf(wave*envelope,-0.75,0.75)
  if i==0 or i==count-1:
   value = 0.0
  bytes.encode_s16(i*2,roundi(value*32767.0))
 return pcm_stream(bytes)

# Camadas periodicas de quatro segundos. Frequencias multiplas de 1/4 Hz
# garantem continuidade matematica do loop; nao e uma faixa musical.
static func ambience(id: String) -> AudioStreamWAV:
 if not id in AMBIENCES:
  return null
 var count: int = RATE*LOOP_SECONDS
 var bytes = PackedByteArray()
 bytes.resize(count*2)
 for i in range(count):
  var p: float = TAU*float(i)/float(count)
  var breath: float = 0.62+0.20*sin(p)+0.13*cos(p*3.0)
  var sample: float = 0.0
  match id:
   "stone":
    sample = breath*(0.09*sin(p*184.0)+0.042*sin(p*277.0)+0.024*sin(p*391.0+sin(p)))
   "forge":
    sample = (0.055+0.034*cos(p*5.0))*sin(p*232.0)+0.037*sin(p*348.0)+0.021*sin(p*697.0+2.0*sin(p*4.0))
   "arcane":
    sample = breath*(0.056*sin(p*220.0)+0.040*sin(p*330.0+0.5*sin(p*2.0))+0.027*sin(p*441.0))
  bytes.encode_s16(i*2,roundi(clampf(sample,-0.2,0.2)*32767.0))
 return pcm_stream(bytes,true)
