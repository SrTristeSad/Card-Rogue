extends Node
# Trilha original sintetizada a partir de eventos editaveis.
# Unidade dos eventos: colcheias; cada tema tem 32 colcheias (4 compassos).
# [inicio, duracao, nota MIDI, intensidade]
const RATE = 16000
const THEMES = {
 "explore": {"bpm":96,"lead":[[0,3,69,0.7],[4,2,72,0.6],[6,2,71,0.5],[9,3,65,0.6],[13,2,67,0.5],[16,3,69,0.7],[20,2,74,0.6],[22,2,72,0.55],[25,3,71,0.6],[29,2,64,0.5]],"bass":[[0,7,45,0.7],[8,7,41,0.7],[16,7,43,0.7],[24,7,40,0.7]]},
 "battle": {"bpm":120,"lead":[[0,2,69,0.8],[3,1,72,0.65],[4,2,74,0.8],[7,1,72,0.6],[8,2,65,0.8],[11,1,69,0.6],[12,3,67,0.7],[16,2,69,0.8],[19,1,72,0.7],[20,2,76,0.85],[23,1,74,0.65],[24,2,71,0.8],[27,1,67,0.65],[28,3,68,0.75]],"bass":[[0,3,45,0.8],[4,3,45,0.7],[8,3,41,0.8],[12,3,41,0.7],[16,3,43,0.8],[20,3,43,0.7],[24,3,40,0.8],[28,3,40,0.7]]},
 "boss": {"bpm":132,"lead":[[0,2,69,0.85],[2,2,70,0.7],[4,3,76,0.85],[8,2,67,0.8],[10,2,68,0.7],[12,3,74,0.85],[16,2,65,0.8],[18,2,69,0.75],[20,3,77,0.9],[24,2,64,0.8],[26,2,71,0.7],[28,3,68,0.8]],"bass":[[0,3,45,0.9],[4,3,45,0.8],[8,3,43,0.9],[12,3,43,0.8],[16,3,41,0.9],[20,3,41,0.8],[24,3,40,0.9],[28,3,40,0.8]]}
}
const EFFECTS = {
 "card":[[0.00,0.10,72,0.8],[0.06,0.12,76,0.6]],
 "hit":[[0.00,0.12,45,0.9],[0.02,0.09,38,0.7]],
 "guard":[[0.00,0.14,55,0.7],[0.04,0.12,62,0.6]],
 "potion":[[0.00,0.12,64,0.7],[0.10,0.12,69,0.7],[0.20,0.20,76,0.65]],
 "victory":[[0.00,0.18,60,0.7],[0.16,0.18,64,0.7],[0.32,0.18,67,0.7],[0.48,0.32,72,0.8]],
 "defeat":[[0.00,0.25,60,0.65],[0.23,0.25,56,0.6],[0.46,0.38,52,0.55]]
}
var music: AudioStreamPlayer
var voices: Array[AudioStreamPlayer] = []
var cache: Dictionary = {}
var current_theme: String = ""
var music_volume: int = 45
var effects_volume: int = 65
var next_voice: int = 0
var audio_available: bool = true

func _ready() -> void:
 audio_available = DisplayServer.get_name() != "headless"
 music = AudioStreamPlayer.new()
 add_child(music)
 for i in range(4):
  var player = AudioStreamPlayer.new()
  add_child(player)
  voices.append(player)

func set_volumes(music_level: int, effects_level: int) -> void:
 music_volume = clampi(music_level,0,100)
 effects_volume = clampi(effects_level,0,100)
 if is_instance_valid(music):
  music.volume_db = linear_to_db(maxf(0.001,float(music_volume)/100.0))
  if music_volume==0:
   music.stop()
 for voice in voices:
  voice.volume_db = linear_to_db(maxf(0.001,float(effects_volume)/100.0))
  if effects_volume==0:
   voice.stop()

func update_theme(id: String) -> void:
 if not audio_available or not is_instance_valid(music):
  return
 if music_volume==0 or id.is_empty():
  if music.playing:
   music.stop()
  current_theme = ""
  return
 if current_theme==id and music.playing:
  return
 if not THEMES.has(id):
  return
 current_theme = id
 var key: String = "theme:"+id
 if not cache.has(key):
  cache[key] = build_theme(id)
 music.stream = cache[key]
 music.volume_db = linear_to_db(maxf(0.001,float(music_volume)/100.0))
 music.play()

func cue(id: String) -> void:
 if not audio_available or effects_volume==0 or voices.is_empty() or not EFFECTS.has(id):
  return
 var key: String = "effect:"+id
 if not cache.has(key):
  cache[key] = build_effect(id)
 var voice: AudioStreamPlayer = voices[next_voice]
 next_voice = (next_voice+1)%voices.size()
 voice.stream = cache[key]
 voice.volume_db = linear_to_db(maxf(0.001,float(effects_volume)/100.0))
 voice.play()

func add_note(samples: PackedFloat32Array, start: float, duration: float, midi: int, gain: float, timbre: int) -> void:
 var begin: int = maxi(0,roundi(start*RATE))
 var count: int = mini(samples.size()-begin,maxi(1,roundi(duration*RATE)))
 var frequency: float = 440.0*pow(2.0,float(midi-69)/12.0)
 for i in range(count):
  var t: float = float(i)/RATE
  var release: float = minf(1.0,float(count-i-1)/(RATE*0.045))
  var attack: float = minf(1.0,t/0.012)
  var envelope: float = attack*release
  var angle: float = TAU*frequency*t
  var tone: float = sin(angle)
  if timbre==1:
   tone = 0.78*tone+0.22*sin(angle*2.0)
   envelope *= exp(-1.3*t)
  elif timbre==2:
   tone = 0.65*tone+0.22*sin(angle*2.0)+0.13*sin(angle*3.0)
   envelope *= exp(-8.0*t)
  samples[begin+i] += tone*envelope*gain

func make_stream(samples: PackedFloat32Array, looped: bool) -> AudioStreamWAV:
 var bytes = PackedByteArray()
 bytes.resize(samples.size()*2)
 for i in range(samples.size()):
  bytes.encode_s16(i*2,roundi(clampf(samples[i],-0.95,0.95)*32767.0))
 var stream = AudioStreamWAV.new()
 stream.format = AudioStreamWAV.FORMAT_16_BITS
 stream.mix_rate = RATE
 stream.stereo = false
 stream.data = bytes
 if looped:
  stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
  stream.loop_begin = 0
  stream.loop_end = samples.size()
 return stream

func build_theme(id: String) -> AudioStreamWAV:
 var score: Dictionary = THEMES[id]
 var eighth: float = 30.0/float(score.bpm)
 var samples = PackedFloat32Array()
 samples.resize(roundi(32.0*eighth*RATE))
 for event in score.lead:
  add_note(samples,float(event[0])*eighth,float(event[1])*eighth,int(event[2]),float(event[3])*0.19,1)
 for event in score.bass:
  add_note(samples,float(event[0])*eighth,float(event[1])*eighth,int(event[2]),float(event[3])*0.13,0)
  if id!="explore":
   add_note(samples,float(event[0])*eighth,0.13,int(event[2])-12,0.12,2)
 return make_stream(samples,true)

func build_effect(id: String) -> AudioStreamWAV:
 var samples = PackedFloat32Array()
 samples.resize(RATE)
 for event in EFFECTS[id]:
  add_note(samples,float(event[0]),float(event[1]),int(event[2]),float(event[3])*0.28,2)
 return make_stream(samples,false)
