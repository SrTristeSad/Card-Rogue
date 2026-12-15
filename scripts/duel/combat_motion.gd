extends RefCounted
# Plano de apresentacao: nao altera HP, energia, regras, RNG ou eventos.
static func is_ranged(kind: String) -> bool:
 return kind in ["magic","arrow"]

static func animation(kind: String,fused: bool) -> String:
 return "special" if fused or kind in ["magic","combo","counter"] else "attack"

static func contact_plan(home: Vector2,target: Vector2,stage_width: float,kind: String,fused: bool = false) -> Dictionary:
 var direction: float = signf(target.x-home.x)
 var distance: float = absf(target.x-home.x)
 # O centro dos sprites nao deve se sobrepor, nem ultrapassar o alvo.
 var reach: float = minf(distance,clampf(stage_width*0.07,54.0,88.0))
 var contact: Vector2 = Vector2(target.x-direction*reach,home.y)
 var travel: float = absf(contact.x-home.x)
 var retreat: Vector2 = Vector2(clampf(home.x-direction*(12.0 if kind=="heavy" or fused else 8.0),0.0,maxf(0.0,stage_width)),home.y)
 var velocity: float = 1800.0 if kind=="counter" else (1250.0 if kind=="heavy" else 1550.0)
 return {"home":home,"anticipation":retreat,"contact":contact,"reach":reach,"approach_time":clampf(travel/velocity,0.12,0.43),"windup_time":0.10 if fused or kind=="heavy" else 0.055,"return_time":clampf(travel/1900.0,0.13,0.34)}

# Momento aproximado do golpe/soltura, derivado da folha existente.
# Limitado para nao atrasar duelos quando houver muitas reacoes.
static func impact_delay(frame_count: int,fps: float,ranged: bool) -> float:
 var total: float = float(maxi(1,frame_count))/maxf(1.0,fps)
 return clampf(total*(0.30 if ranged else 0.42),0.075,0.22)
