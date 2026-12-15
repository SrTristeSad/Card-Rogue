extends RefCounted
const Score = preload("res://scripts/duel/music_score.gd")
const Audio = preload("res://scripts/duel/duel_audio.gd")
const RATE = 22050
const IDS = ["battle","boss","victory","defeat"]

static func track_for(rank: String,winner: int) -> String:
 if winner!=-1:
  return "victory" if winner==0 else "defeat"
 return "boss" if rank in ["CHEFE","MINICHEFE"] else "battle"

static func score(id: String) -> Dictionary:
 return Score.SCORES.get(id,{})

static func duration_frames(id: String) -> int:
 var data: Dictionary = score(id)
 if data.is_empty():
  return 0
 return roundi(float(data.bars.size())*4.0*60.0/float(data.bpm)*RATE)

# [tempo, duracao, MIDI, velocity, timbre, ganho].
static func events(id: String) -> Array:
 var data: Dictionary = score(id)
 if data.is_empty():
  return []
 var result: Array = []
 for i in range(data.bars.size()):
  var bar: Array = data.bars[i]
  var base: float = float(i)*4.0
  var root: int = int(bar[0])
  var chord: Array = bar[1]
  for note in bar[2]:
   result.append([base+float(note[0]),note[1],note[2],note[3],"lead" if id=="boss" else "flute",0.48])
  if id=="boss":
   for pattern in [[0,0],[0.75,0],[1.5,12],[2,0],[2.75,7],[3.5,0]]:
    result.append([base+float(pattern[0]),0.38,root+int(pattern[1]),82 if float(pattern[0]) in [0.0,2.0] else 65,"bass",0.40])
   for j in range(8):
    result.append([base+float(j)*0.5,0.32,chord[[0,1,2,1][j%4]],64,"pluck",0.37])
   for beat in [[0,36,86],[1.5,36,65],[2,38,73],[3.5,42,56]]:
    result.append([base+float(beat[0]),0.12,beat[1],beat[2],"drums",0.22])
  elif not bool(data.loop):
   result.append([base,3.5,root,75 if id=="victory" else 55,"bass",0.40])
   for pitch in chord:
    result.append([base,3.5,pitch,70 if id=="victory" else 48,"strings",0.37])
  else:
   for pattern in [[0,0,1.4],[2,7,0.65],[3,0,0.65]]:
    result.append([base+float(pattern[0]),pattern[2],root+int(pattern[1]),68 if float(pattern[0])==0.0 else 55,"bass",0.40])
   for j in range(4):
    result.append([base+float(j),0.8,chord[[0,1,2,1][j]],60,"pluck",0.37])
 return result

# Nao acessa Nodes, arquivos ou recursos de audio. Pode executar em Thread.
static func render_pcm(id: String) -> PackedByteArray:
 var count: int = duration_frames(id)
 if count<=0:
  return PackedByteArray()
 var data: Dictionary = score(id)
 var frames_per_beat: float = 60.0*RATE/float(data.bpm)
 var mix = PackedFloat32Array()
 mix.resize(count)
 var rng = RandomNumberGenerator.new()
 rng.seed = int(id.hash())
 for note in events(id):
  var start: int = roundi(float(note[0])*frames_per_beat)
  var length: int = mini(count-start,roundi(float(note[1])*frames_per_beat))
  if length<2:
   continue
  var pitch: int = int(note[2])
  var gain: float = float(note[3])/127.0*float(note[5])
  var timbre: String = str(note[4])
  var omega: float = TAU*440.0*pow(2.0,float(pitch-69)/12.0)/RATE
  var attack: float = 0.075 if timbre=="strings" else (0.022 if timbre=="flute" else 0.009)
  var release: float = 0.095 if timbre=="strings" else 0.035
  var duration: float = float(length-1)/RATE
  var noise: float = 0.0
  for i in range(length):
   var seconds: float = float(i)/RATE
   var phase: float = omega*float(i)
   var env: float = minf(1.0,seconds/attack)*minf(1.0,(duration-seconds)/release)
   var sample: float = 0.0
   match timbre:
    "flute":
     sample = 0.83*sin(phase+0.08*sin(TAU*5.0*seconds))+0.12*sin(phase*2.0)
    "lead":
     sample = 0.63*sin(phase)+0.22*sin(phase*2.0)+0.10*sin(phase*3.0)
    "bass":
     sample = 0.81*sin(phase)+0.17*sin(phase*2.0)
    "pluck":
     sample = (0.61*sin(phase)+0.25*sin(phase*2.0)+0.11*sin(phase*3.0))*exp(-3.5*seconds)
    "strings":
     sample = 0.54*sin(phase)+0.21*sin(phase*2.0+0.11*sin(TAU*3.0*seconds))+0.15*sin(phase*3.0)
    "drums":
     noise = lerpf(noise,rng.randf_range(-1.0,1.0),0.55)
     if pitch==36:
      sample = sin(TAU*(85.0*seconds-140.0*seconds*seconds))*exp(-23.0*seconds)
     else:
      sample = (0.75*noise+0.15*sin(TAU*175.0*seconds))*exp(-(30.0 if pitch==42 else 18.0)*seconds)
   mix[start+i] += sample*env*gain
 var peak: float = 0.0
 for sample in mix:
  peak = maxf(peak,absf(sample))
 var scale: float = minf(2.0,0.62/maxf(peak,0.001))
 var bytes = PackedByteArray()
 bytes.resize(count*2)
 var fade_frames: float = RATE*0.008
 for i in range(count):
  var edge: float = minf(1.0,minf(float(i),float(count-i-1))/fade_frames)
  bytes.encode_s16(i*2,roundi(clampf(mix[i]*scale*edge,-0.62,0.62)*32767.0))
 return bytes

# Cria o recurso apenas na thread principal.
static func stream_from_pcm(id: String,bytes: PackedByteArray) -> AudioStreamWAV:
 if bytes.is_empty() or score(id).is_empty() or bytes.size()!=duration_frames(id)*2:
  return null
 return Audio.pcm_stream(bytes,bool(score(id).loop))
