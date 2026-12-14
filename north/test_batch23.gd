extends SceneTree
var g
func _initialize():run.call_deferred()
func redraw():
 g.queue_redraw()
 await process_frame
 await process_frame
func tap(key):
 for pair in g.buttons:
  if pair[1]==key:
   var at=pair[0].get_center()
   g.touch(7,at,true)
   g.touch(7,at,false)
   return
 assert(false,"Missing workshop action "+key)
func run():
 g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://batch23"
 g.run.s.sound=false
 g.set_process(false)
 var l=g.life
 g.go("craft")
 g.bag["Ягоды"]=3
 await redraw()
 tap("work:next")
 await redraw()
 tap("work:pick:21")
 await redraw()
 tap("work:amount:3")
 assert(l.batch==3)
 await redraw()
 tap("work:amount:4")
 await redraw()
 tap("work:order:21")
 assert(l.s.queue.is_empty() and g.bag["Ягоды"]==3)
 await redraw()
 tap("work:amount:3")
 await redraw()
 tap("work:order:21")
 assert(g.bag["Ягоды"]==0 and l.batch==1)
 var line=l.jobs(0)
 var sec=l.duration(g,l.recipes[21])
 assert(line.size()==3 and line[0][3]==3)
 assert(line[0][0]==line[1][4] and line[1][0]==line[2][4])
 assert(is_equal_approx(line[2][0]-line[0][4],3.*sec))
 g.bag["Ягоды"]=8
 assert(l.limit(g,l.recipes[21],line)==2)
 l.craft(g,21,3)
 l.craft(g,21,0)
 assert(g.bag["Ягоды"]==8 and l.s.queue.size()==3)
 l.craft(g,21,2)
 assert(g.bag["Ягоды"]==6 and l.jobs(0).size()==5)
 await redraw()
 tap("work:mode:2")
 await redraw()
 assert(l.mode==2 and g.disk.read().stats.queue.size()==5)
 print("PASS multi-output batches, tap controls, capacity and atomic payment")
 g.restore()
 var xp=l.s.xp
 var done=g.run.s.daily[2]
 for item in l.s.queue:item[0]=0
 l.finish(g)
 l.finish(g)
 assert(l.s.queue.is_empty() and g.bag["Семена"]==15)
 assert(l.s.xp==xp+5*l.config.xp and g.run.s.daily[2]==done+5)
 print("PASS queue timing, save, rewards exactly once")
 quit()
