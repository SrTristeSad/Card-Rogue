extends SceneTree
const DuelEngine = preload("res://scripts/duel/engine.gd")
const Catalog = preload("res://scripts/duel/cards.gd")
const AI = preload("res://scripts/duel/ai.gd")
var checks: int = 0
var failures: int = 0

func _initialize() -> void:
 call_deferred("run")

func check(ok: bool, name: String) -> void:
 checks += 1
 if not ok:
  failures += 1
  printerr("FAIL: "+name)

func fixture() -> RefCounted:
 var game = DuelEngine.new()
 game.setup(Catalog.DECKS.warrior,Catalog.DECKS.mage,123)
 return game

func run() -> void:
 var game = fixture()
 check(game.sides[0].hand.size()==5 and game.sides[1].hand.size()==5,"cinco cartas iniciais")
 var second = fixture()
 check(second.sides[0].hand==game.sides[0].hand,"embaralhamento deterministico")
 game.sides[0].hand = ["strike","strike","guard","dodge","heavy"]
 check(game.play(0,0) and game.sides[1].hp==65,"ataque aplica dano")
 check(not game.play(0,0) and game.sides[0].energy==2,"segundo ataque proibido sem gastar")
 check(game.play(0,1) and game.sides[0].field.size()==1,"prepara guarda")
 check(not game.play(1,0),"fora do turno")
 check(game.end_turn(0) and game.sides[1].energy==3 and game.sides[1].hand.size()==5,"abertura igual")
 game.sides[1].hand = ["strike","heavy"]
 check(game.play(1,0) and game.sides[0].hp==72,"guarda reage ao ataque")
 check(game.sides[0].field.is_empty(),"reacao consumida")
 var remaining: int = game.sides[0].hand.size()
 game.end_turn(1)
 check(game.sides[0].energy==4 and game.sides[0].hand.size()==remaining+1,"acumula energia e preserva mao")
 game.sides[0].hand = ["dodge","ward","vengeance","guard"]
 game.sides[0].energy = 20
 check(game.play(0,0) and game.play(0,0) and game.play(0,0),"tres reacoes")
 check(not game.play(0,0) and game.sides[0].field.size()==3,"quarto espaco bloqueado")
 game.end_turn(0)
 game.end_turn(1)
 check(game.sides[0].field.size()==2 and game.sides[0].field[0].remaining==2 and game.sides[0].field[1].remaining==0,"expiracao e persistencia")
 check(game.sides[0].energy==9,"limite energia")
 game = fixture()
 game.sides[0].hand = ["double_cut"]
 game.sides[0].energy = 4
 check(game.play(0,0) and game.sides[1].hp==48 and game.sides[0].attacked,"combo dois golpes uma acao")
 game = fixture()
 game.sides[0].hand = ["heavy"]
 game.sides[1].field = [{"id":"dodge","remaining":1}]
 check(game.play(0,0) and game.sides[1].hp==72,"esquiva cancela ataque pesado")
 game = fixture()
 game.sides[0].hp = 5
 game.sides[0].hand = ["strike"]
 game.sides[1].field = [{"id":"riposte","remaining":2}]
 check(game.play(0,0) and game.winner==1 and game.sides[1].hp==72,"contra-ataque letal interrompe golpe")
 game = fixture()
 var view: Dictionary = game.view_for(0)
 check(not view.opponent.has("hand") and not view.opponent.has("field") and not view.opponent.has("draw"),"IA nao recebe cartas ocultas")
 var finished: int = 0
 for seed_value in range(20):
  game = DuelEngine.new()
  game.setup(Catalog.DECKS.warrior,Catalog.DECKS.mage,seed_value)
  for t in range(100):
   if game.winner!=-1:
    break
   var actor: int = game.active
   for action in range(10):
    var choice: int = AI.choose(game.view_for(actor))
    if choice<0:
     break
    if not game.play(actor,choice):
     check(false,"IA retornou jogada ilegal")
     break
    if game.winner!=-1:
     break
   if game.winner==-1:
    game.end_turn(actor)
  if game.winner!=-1:
   finished += 1
 check(finished==20,"vinte duelos IA contra IA terminam")
 print("CARD_ROGUE_DUEL: %d checks, %d failures" % [checks,failures])
 quit(0 if failures==0 else 1)
