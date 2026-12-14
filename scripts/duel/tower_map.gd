extends Control
signal encountered
const Actor = preload("res://scripts/actor.gd")
const WIDTH = 15
const HEIGHT = 9
const CELL = 48
const DIRECTIONS = [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]
const COLORS = [
 {"wall":"34333c","floor":"706458","trim":"b2a18a","void":"1b1a24"},
 {"wall":"39314b","floor":"5f5575","trim":"a99ac5","void":"1c182b"},
 {"wall":"4f313a","floor":"795052","trim":"c28b82","void":"291a20"}
]
var cells: Dictionary = {}
var visited: Dictionary = {}
var position_cell: Vector2i = Vector2i(1,1)
var goal: Vector2i = Vector2i(1,1)
var palette: Dictionary = COLORS[0]
var hero: AnimatedSprite2D
var enemy: AnimatedSprite2D
var moving: bool = false
var finished: bool = false
var motion: bool = true
var boss: bool = false

static func generate(seed_value: int) -> Dictionary:
 var rng = RandomNumberGenerator.new()
 rng.seed = seed_value
 var open: Dictionary = {Vector2i(1,1):true}
 var stack: Array[Vector2i] = [Vector2i(1,1)]
 while not stack.is_empty():
  var here: Vector2i = stack.back()
  var options: Array[Vector2i] = []
  for direction in DIRECTIONS:
   var next: Vector2i = here+direction*2
   if next.x>0 and next.y>0 and next.x<WIDTH-1 and next.y<HEIGHT-1 and not open.has(next):
    options.append(next)
  if options.is_empty():
   stack.pop_back()
   continue
  var chosen: Vector2i = options[rng.randi_range(0,options.size()-1)]
  open[(here+chosen)/2] = true
  open[chosen] = true
  stack.append(chosen)
 # Two additional passages create alternative paths; all cells remain connected.
 for i in range(2):
  var shortcuts: Array[Vector2i] = []
  for y in range(1,HEIGHT-1):
   for x in range(1,WIDTH-1):
    var p = Vector2i(x,y)
    if open.has(p):
     continue
    if (open.has(p+Vector2i(1,0)) and open.has(p-Vector2i(1,0))) or (open.has(p+Vector2i(0,1)) and open.has(p-Vector2i(0,1))):
     shortcuts.append(p)
  if not shortcuts.is_empty():
   open[shortcuts[rng.randi_range(0,shortcuts.size()-1)]] = true
 var distances: Dictionary = {Vector2i(1,1):0}
 var queue: Array[Vector2i] = [Vector2i(1,1)]
 var far: Vector2i = Vector2i(1,1)
 var cursor: int = 0
 while cursor<queue.size():
  var here: Vector2i = queue[cursor]
  cursor += 1
  if int(distances[here])>int(distances[far]):
   far = here
  for direction in DIRECTIONS:
   var next: Vector2i = here+direction
   if open.has(next) and not distances.has(next):
    distances[next] = int(distances[here])+1
    queue.append(next)
 return {"cells":open,"goal":far,"distance":distances[far]}

static func path_between(open: Dictionary,start: Vector2i,destination: Vector2i) -> Array[Vector2i]:
 var result: Array[Vector2i] = []
 if not open.has(start) or not open.has(destination):
  return result
 var came: Dictionary = {start:start}
 var queue: Array[Vector2i] = [start]
 var cursor: int = 0
 while cursor<queue.size():
  var here: Vector2i = queue[cursor]
  cursor += 1
  if here==destination:
   break
  for direction in DIRECTIONS:
   var next: Vector2i = here+direction
   if open.has(next) and not came.has(next):
    came[next] = here
    queue.append(next)
 if not came.has(destination):
  return result
 var current: Vector2i = destination
 while current!=start:
  result.push_front(current)
  current = came[current]
 return result

func configure(seed_value: int,tower: int,floor_index: int,hero_id: String,enemy_id: String,animate: bool) -> void:
 var generated: Dictionary = generate(seed_value)
 cells = generated.cells
 goal = generated.goal
 palette = COLORS[clampi(tower-1,0,2)]
 boss = floor_index==3
 motion = animate and DisplayServer.get_name()!="headless"
 custom_minimum_size = Vector2(WIDTH*CELL,HEIGHT*CELL)
 size_flags_horizontal = Control.SIZE_EXPAND_FILL
 mouse_filter = Control.MOUSE_FILTER_STOP
 visited[position_cell] = true
 hero = Actor.new()
 add_child(hero)
 hero.configure(hero_id,false)
 hero.scale *= 0.20
 enemy = Actor.new()
 add_child(enemy)
 enemy.configure(enemy_id,true)
 enemy.scale *= 0.20
 resized.connect(refresh_positions)
 refresh_positions()

func origin() -> Vector2:
 return Vector2(floorf((size.x-WIDTH*CELL)/2.0),0)

func feet(cell: Vector2i) -> Vector2:
 return origin()+Vector2(cell)*CELL+Vector2(CELL*0.5,CELL*0.84)

func refresh_positions() -> void:
 if is_instance_valid(hero):
  hero.position = feet(position_cell)
 if is_instance_valid(enemy):
  enemy.position = feet(goal)
 queue_redraw()

func _draw() -> void:
 if cells.is_empty():
  return
 var base: Vector2 = origin()
 draw_rect(Rect2(base,Vector2(WIDTH*CELL,HEIGHT*CELL)),Color(palette["void"]))
 for y in range(HEIGHT):
  for x in range(WIDTH):
   var p = Vector2i(x,y)
   var rect = Rect2(base+Vector2(p)*CELL,Vector2(CELL,CELL))
   if cells.has(p):
    draw_rect(rect.grow(-1),Color(palette["floor"]).lightened(0.07 if (x+y)%2==0 else 0.0))
    draw_rect(rect.grow(-3),Color(Color(palette["trim"]),0.18),false,1)
    if visited.has(p):
     draw_circle(rect.get_center()+Vector2(0,15),3,Color("b9a989"))
    if p==goal:
     draw_rect(rect.grow(-3),Color("ae554c") if boss else Color("d2ad62"),false,3)
     draw_circle(rect.get_center()+Vector2(0,12),15,Color(0.8,0.25,0.12,0.35))
   else:
    draw_rect(rect.grow(-1),Color(palette["wall"]))
    draw_rect(Rect2(rect.position+Vector2(2,2),Vector2(CELL-4,7)),Color(palette["wall"]).lightened(0.17))
    draw_line(rect.position+Vector2(0,24),rect.position+Vector2(CELL,24),Color(palette["void"]),2)
    var offset: float = 12.0 if y%2==0 else 32.0
    draw_line(rect.position+Vector2(offset,0),rect.position+Vector2(offset,24),Color(palette["void"]),2)
 draw_rect(Rect2(base,Vector2(WIDTH*CELL,HEIGHT*CELL)),Color(palette["trim"]),false,2)

func move_by(direction: Vector2i) -> void:
 if moving or finished or direction not in DIRECTIONS:
  return
 var next: Vector2i = position_cell+direction
 if cells.has(next):
  await travel([next])

func _gui_input(event: InputEvent) -> void:
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
  accept_event()
  if moving or finished:
   return
  var local: Vector2 = event.position-origin()
  var destination = Vector2i(floori(local.x/CELL),floori(local.y/CELL))
  var path: Array[Vector2i] = path_between(cells,position_cell,destination)
  if not path.is_empty():
   await travel(path)

func _input(event: InputEvent) -> void:
 if not event is InputEventKey or not event.pressed or event.is_echo() or not is_visible_in_tree():
  return
 var direction = Vector2i.ZERO
 if event.is_action_pressed("ui_left") or event.keycode==KEY_A:
  direction = Vector2i.LEFT
 elif event.is_action_pressed("ui_right") or event.keycode==KEY_D:
  direction = Vector2i.RIGHT
 elif event.is_action_pressed("ui_up") or event.keycode==KEY_W:
  direction = Vector2i.UP
 elif event.is_action_pressed("ui_down") or event.keycode==KEY_S:
  direction = Vector2i.DOWN
 if direction!=Vector2i.ZERO:
  get_viewport().set_input_as_handled()
  await move_by(direction)

func travel(path: Array) -> void:
 if moving or finished:
  return
 moving = true
 for next in path:
  if not cells.has(next) or (Vector2(next-position_cell)).length_squared()!=1.0:
   break
  if next.x!=position_cell.x:
   hero.flip_h = next.x<position_cell.x
  position_cell = next
  visited[next] = true
  if motion:
   var tween = create_tween()
   var landing: Vector2 = feet(next)
   var midpoint: Vector2 = (hero.position+landing)*0.5-Vector2(0,4)
   tween.tween_property(hero,"position",midpoint,0.07)
   tween.tween_property(hero,"position",landing,0.07)
   await tween.finished
  else:
   hero.position = feet(next)
  queue_redraw()
  if position_cell==goal:
   finished = true
   moving = false
   encountered.emit()
   return
 moving = false
