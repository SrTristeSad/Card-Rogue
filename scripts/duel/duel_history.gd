extends RefCounted
const Catalog = preload("res://scripts/duel/cards.gd")
const PAGE_SIZE = 18
const FILTERS = ["all","cards","health","effects"]
const FILTER_NAMES = ["Tudo","Cartas e fusões","Vida e bloqueios","Efeitos e energia"]
const EFFECTS = {"shield":"Bloqueio","counter":"Contra-ataque","heal":"Cura","cancel":"Cancelamento","energy":"Recarga","drain_energy":"Dreno de energia","weaken":"Redução de dano","focus":"Foco","draw":"Compra","cleanse":"Purificação","dispel":"Desarme","regen":"Regeneração","sacrifice":"Sacrifício"}

static func actor_name(side: int) -> String:
 return "Você" if side==0 else "Inimigo"

static func card_title(event: Dictionary) -> String:
 var id: String = str(event.get("id",""))
 var material: String = str(event.get("material",""))
 if not Catalog.DATA.has(id):
  return ""
 if not material.is_empty():
  var combined: Dictionary = Catalog.fuse_cards(id,material)
  if not combined.is_empty():
   return "%s + %s = %s" % [Catalog.DATA[id].name,Catalog.DATA[material].name,combined.name]
 return str(Catalog.DATA[id].name)

static func status_name(id: String) -> String:
 return str(Catalog.STATUS_NAMES.get(id,"Efeito"))

static func effect_name(id: String) -> String:
 return str(EFFECTS.get(id,"Efeito"))

static func row(sequence: int,side: int,category: String,title: String,detail: String = "") -> Dictionary:
 return {"sequence":sequence,"side":side,"category":category,"title":title,"detail":detail}

static func empty_stats() -> Dictionary:
 return {"damage":0,"status_damage":0,"fatigue":0,"sacrifice":0,"blocked":0,"healed":0,"attacks":0,"actions":0,"prepared":0,"revealed":0,"fusions":0}

# Projecao somente de eventos ja reproduzidos. Nunca retorna o evento bruto,
# a mao, a pilha ou o campo. Preparos permanecem anonimos, assim como as
# reacoes inimigas que expiraram sem revelar. Desarme segue a revelacao publica.
static func build(events: Array,visible_count: int,winner: int = -1) -> Dictionary:
 var totals: Array = [empty_stats(),empty_stats()]
 var rows: Array = [row(0,-1,"effects","Início do duelo","Rodada 1 | Seu turno")]
 var count: int = clampi(visible_count,0,events.size())
 for i in range(count):
  var event: Dictionary = events[i]
  var kind: String = str(event.get("type",""))
  var side: int = int(event.get("side",-1))
  if side<0 or side>1:
   continue
  var who: String = actor_name(side)
  var stats: Dictionary = totals[side]
  var title: String = ""
  var detail: String = ""
  var category: String = "effects"
  var amount: int = int(event.get("amount",0))
  match kind:
   "prepared":
    stats.prepared += 1
    category = "cards"
    title = who+" preparou uma armadilha oculta"
    detail = "Energia restante: %d EN" % int(event.get("energy_after",0))
   "attack","action":
    category = "cards"
    var card: String = card_title(event)
    var fused: bool = not str(event.get("material","")).is_empty()
    if kind=="attack":
     stats.attacks += 1
    else:
     stats.actions += 1
    if fused:
     stats.fusions += 1
    title = who+(" fundiu cartas" if fused else (" declarou um ataque" if kind=="attack" else " usou uma ação"))
    detail = card+" | %d EN restantes" % int(event.get("energy_after",0))
   "reaction":
    category = "cards"
    var first: bool = bool(event.get("first",true))
    if first:
     stats.revealed += 1
     if not str(event.get("material","")).is_empty():
      stats.fusions += 1
    title = who+(" revelou uma armadilha" if first else " ativou outro efeito da armadilha")
    var effect: String = str(event.get("effect",""))
    detail = "%s | %s" % [card_title(event),effect_name(effect)]
    if effect!="cancel":
     detail += " %d" % int(event.get("value",0))
   "dispel":
    category = "cards"
    title = who+" perdeu uma armadilha por desarme"
    detail = card_title(event)
   "expired":
    category = "cards"
    title = who+" perdeu uma armadilha expirada"
    # O motor guarda o ID para o descarte, mas a interface nao o revela ao rival.
    detail = card_title(event) if side==0 else "Identidade não revelada."
   "damage":
    category = "health"
    stats.damage += amount
    var blocked: int = int(event.get("blocked",0))
    stats.blocked += blocked
    var source: int = int(event.get("source",-1))
    title = "%s perdeu %d HP" % [who,amount]
    detail = ("Contra-ataque" if str(event.get("school",""))=="counter" else card_title(event))
    if source in [0,1]:
     detail = actor_name(source)+" → "+who+(" | "+detail if not detail.is_empty() else "")
    if int(event.get("hit_count",1))>1:
     detail += " | Golpe %d/%d" % [int(event.get("hit",1)),int(event.hit_count)]
    detail += " | %d bloqueado(s) | %d HP restantes" % [blocked,int(event.get("hp_after",0))]
   "heal":
    category = "health"
    stats.healed += amount
    title = "%s recuperou %d HP" % [who,amount]
    detail = "%d HP restantes" % int(event.get("hp_after",0))
   "status_tick":
    category = "health"
    stats.status_damage += amount
    title = "%s perdeu %d HP por %s" % [who,amount,status_name(str(event.get("status","")))]
    detail = "%d HP restantes | %d turno(s) de efeito" % [int(event.get("hp_after",0)),int(event.get("remaining",0))]
   "fatigue","sacrifice":
    category = "health"
    stats[kind] += amount
    title = "%s perdeu %d HP por %s" % [who,amount,"fadiga" if kind=="fatigue" else "sacrifício"]
    detail = "%d HP restantes" % int(event.get("hp_after",0))
   "status":
    title = who+" sofreu "+status_name(str(event.get("status","")))
    detail = "%d turno(s)" % int(event.get("remaining",0))
   "cleanse":
    title = who+" purificou efeitos"
    var names: Array[String] = []
    for id in event.get("removed",[]):
     names.append(status_name(str(id)))
    detail = ", ".join(names)
   "energy":
    title = "%s: %+d EN" % [who,amount]
    detail = "%d EN restantes" % int(event.get("energy_after",0))
   "action_draw":
    title = "%s comprou %d carta(s)" % [who,amount]
   "overflow":
    title = who+" descartou uma compra por mão cheia"
   "regen_start":
    title = who+" iniciou regeneração"
    detail = "%d HP por turno | %d turno(s)" % [amount,int(event.get("remaining",0))]
   "boss_power":
    title = who+" ativou "+str(event.get("name","Poder especial"))
    detail = "%s %d" % [effect_name(str(event.get("effect",""))),int(event.get("value",0))]
   "critical":
    title = who+" acertou um crítico"
   "conditional_bonus":
    title = "%s recebeu +%d de dano" % [who,amount]
    detail = "Execução" if str(event.get("kind",""))=="execution" else "Oportunidade"
   "pierce":
    title = "%s ignorou %d de proteção" % [who,amount]
   "weaken":
    title = "Ataque de %s reduzido em %d" % [who,amount]
   "interrupted":
    title = "Ataque de %s interrompido" % who
    detail = "Esquiva" if str(event.get("reason",""))=="dodge" else "Contra-ataque"
   "turn":
    title = "Rodada %d | %s" % [int(event.get("round",1)),"Seu turno" if side==0 else "Turno inimigo"]
    detail = "%d EN restantes" % int(event.get("energy_after",0))
   _:
    # Tipos desconhecidos nao copiam texto nem dados privados.
    continue
  rows.append(row(i+1,side,category,title,detail))
 if count==events.size() and winner in [0,1]:
  rows.append(row(count+1,-1,"effects","Vitória" if winner==0 else "Derrota","Duelo encerrado"))
 return {"rows":rows,"totals":totals,"visible_count":count}

static func filtered(rows: Array,filter: String) -> Array:
 if filter=="all" or not FILTERS.has(filter):
  return rows.duplicate()
 var result: Array = []
 for entry in rows:
  if str(entry.category)==filter:
   result.append(entry)
 return result

# Paginas a partir dos acontecimentos mais recentes, cada pagina em ordem cronologica.
static func page(rows: Array,index: int) -> Dictionary:
 var pages: int = maxi(1,ceili(float(rows.size())/PAGE_SIZE))
 var selected: int = clampi(index,0,pages-1)
 var end: int = maxi(0,rows.size()-selected*PAGE_SIZE)
 var start: int = maxi(0,end-PAGE_SIZE)
 return {"rows":rows.slice(start,end),"index":selected,"pages":pages,"count":rows.size()}

static func hp_lost(stats: Dictionary) -> int:
 return int(stats.damage)+int(stats.status_damage)+int(stats.fatigue)+int(stats.sacrifice)
