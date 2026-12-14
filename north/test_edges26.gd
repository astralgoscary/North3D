extends SceneTree
var g
func _initialize():run.call_deferred()
func tap(key):
 g.queue_redraw()
 await process_frame
 await process_frame
 for b in g.buttons:
  if b[1]!=key:continue
  var at=b[0].get_center()
  g.touch(0,at,true)
  g.touch(0,at,false)
  return
 assert(false,key)
func run():
 g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://edges26"
 g.set_process(false)
 g.run.s.sound=false
 g.screen=Vector2(960,480)
 g.go("")
 g.mobs.clear()
 for corner in [Vector2(25,25),Vector2(25,2023),Vector2(2023,25),Vector2(2023,2023)]:
  g.hero=corner
  g.axis=Vector2(1024,1024).direction_to(corner)
  for i in 4:g.tick(.1)
  assert(Rect2(15,15,2019,2019).has_point(g.hero))
  assert(g.hero.distance_to(corner)<38)
 g.go("local")
 await tap("trail:open")
 await tap("trail:right")
 await tap("trail:go")
 assert(g.trail.active())
 g.add("Дерево",50)
 g.base.chosen=g.base.cost.keys().find("Вольер")
 g.base.put(g,42)
 var feed=g.bag.get("Корм",0)
 var parts=g.bag.get("Детали",0)
 for i in 3:
  g.hero=g.trail.spot
  await tap("trail:search")
  if i==0:
   var goal=g.trail.spot
   g.restore()
   g.trail.init(g)
   g.farm()
   assert(g.trail.step()==1 and goal.distance_to(g.trail.spot)<1)
 assert(g.page=="trail")
 assert(g.bag["Корм"]==feed+4 and g.bag["Детали"]==parts+8)
 print("PASS four edges, touch, kennel bonus, selected cargo and trail reload")
 quit()
