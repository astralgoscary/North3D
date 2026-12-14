extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://corners26"
 g.set_process(false)
 g.run.s.sound=false
 g.run.s.wins=range(10)
 g.run.s.pumps=range(5)
 var l=g.locator
 l.box=Rect2(30,78,380,380)
 var paths=0
 for i in 40:
  g.action("cmap:"+str(i))
  for corner in [Vector2(24,24),Vector2(24,2024),Vector2(2024,24),Vector2(2024,2024)]:
   var p=corner
   for j in 4:
    if not g.view.land.blocked(g.view.point(p),.72):break
    p=p.move_toward(g.hero,32)
   l.pin(l.plot(p))
   assert(l.point("pin").distance_to(p)<.1)
   l.track(p)
   assert(l.path.size()>50 and l.path[-1].distance_to(p)<30,str([i,corner,l.path.size()]))
   paths+=1
  await process_frame
 print("PASS ",paths," corner routes and pin coordinates on all biome maps")
 quit()
