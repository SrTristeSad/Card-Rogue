extends SceneTree
const Audit = preload("res://scripts/duel/balance_audit.gd")
const Experiment = preload("res://scripts/duel/balance_experiment.gd")

func _initialize() -> void:
 call_deferred("run")

func run() -> void:
 var scan: Dictionary = Audit.scan()
 var matches: Array = []
 var baseline: Dictionary = {}
 var started: int = Time.get_ticks_msec()
 for first in Audit.HEROES:
  for second in Audit.HEROES:
   for seed_value in Experiment.SEEDS:
    var duel: Dictionary = Audit.match_duel(first,second,seed_value)
    matches.append(duel)
    baseline[Experiment.key(first,second,seed_value)] = duel
    if not duel.errors.is_empty():
     printerr("BALANCE_INVALID: "+JSON.stringify(duel))
   print("BALANCE_PAIR: "+first+" vs "+second+" | "+str(matches.size())+" completed attempts")
 var summary: Dictionary = Audit.summarize(matches)
 var comparisons: Array = []
 var experiment_errors: int = 0
 var experiment_count: int = 0
 for spec in Experiment.VARIANTS:
  var comparison: Dictionary = Experiment.compare(spec,baseline,Experiment.SEEDS)
  comparisons.append(comparison)
  experiment_errors += int(comparison.totals.errors)
  experiment_count += comparison.matches.size()
  print("BALANCE_VARIANT: "+str(spec.id)+" "+JSON.stringify({"totals":comparison.totals,"opponents":comparison.opponents,"seats":comparison.seats,"opening":comparison.opening}))
 var report: Dictionary = {"method":{"styles":"balanced for both","attributes":"zero","decks":"starter baseline; one-card replacements in isolated experiments","seeds":Experiment.SEEDS,"ordered_pairs":25,"round_limit":Audit.MAX_ROUNDS,"mirror_excluded_from_class_rates":true,"scope":"offline AI vs AI, not human win rates","trap_opportunities":"per legal decision, not independent hands","comparison":"same seed, seat and opponent; only candidate deck changes"},"static":scan,"summary":summary,"matches":matches,"comparisons":comparisons}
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
  print("BALANCE_CLASS: "+hero+" "+JSON.stringify(summary.classes[hero]))
 print("BALANCE_TRAPS: "+JSON.stringify(summary.trap_metrics))
 print("BALANCE_SUMMARY: "+JSON.stringify({"matches":summary.matches,"completed":summary.completed,"unfinished":summary.unfinished,"errors":summary.errors,"mirrors":summary.mirror_matches,"first_wins":summary.first_wins,"second_wins":summary.second_wins,"round_sum":summary.round_sum,"moves":summary.moves,"fusions":summary.fusions,"fusion_types":summary.fusion_types,"experiment_matches":experiment_count,"experiment_errors":experiment_errors,"elapsed_ms":Time.get_ticks_msec()-started}))
 print("BALANCE_REPORT: "+path)
 quit(0 if summary.errors==0 and summary.matches==400 and summary.completed+summary.unfinished==400 and experiment_count==384 and experiment_errors==0 else 1)
