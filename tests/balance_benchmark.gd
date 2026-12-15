extends SceneTree
const Audit = preload("res://scripts/duel/balance_audit.gd")

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var scan: Dictionary = Audit.scan()
 var matches: Array = []
 var started: int = Time.get_ticks_msec()
 for first in Audit.HEROES:
  for second in Audit.HEROES:
   for seed_value in Audit.SEEDS:
    var duel: Dictionary = Audit.match_duel(first,second,seed_value)
    matches.append(duel)
    if not duel.errors.is_empty():
     printerr("BALANCE_INVALID: "+JSON.stringify(duel))
   print("BALANCE_PAIR: "+first+" vs "+second+" | "+str(matches.size())+" completed attempts")
 var summary: Dictionary = Audit.summarize(matches)
 var report: Dictionary = {"method":{"styles":"balanced for both","attributes":"zero","decks":"starter","seeds":Audit.SEEDS,"ordered_pairs":25,"round_limit":Audit.MAX_ROUNDS,"mirror_excluded_from_class_rates":true,"scope":"offline AI vs AI, not human win rates"},"static":scan,"summary":summary,"matches":matches}
 var args: PackedStringArray = OS.get_cmdline_user_args()
 var path: String = args[0] if not args.is_empty() else "user://balance-report.json"
 var file = FileAccess.open(path,FileAccess.WRITE)
 if file==null:
  printerr("BALANCE_INVALID: cannot write report")
  quit(1)
  return
 file.store_string(JSON.stringify(report,"  "))
 file.close()
 for hero in Audit.HEROES:
  var stats: Dictionary = summary.classes[hero]
  print("BALANCE_CLASS: "+hero+" "+JSON.stringify(stats))
 print("BALANCE_SUMMARY: "+JSON.stringify({"matches":summary.matches,"completed":summary.completed,"unfinished":summary.unfinished,"errors":summary.errors,"mirrors":summary.mirror_matches,"first_wins":summary.first_wins,"second_wins":summary.second_wins,"round_sum":summary.round_sum,"moves":summary.moves,"fusions":summary.fusions,"fusion_types":summary.fusion_types,"elapsed_ms":Time.get_ticks_msec()-started}))
 print("BALANCE_REPORT: "+path)
 quit(0 if summary.errors==0 and summary.matches==100 and summary.completed+summary.unfinished==100 else 1)
