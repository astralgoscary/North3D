extends SceneTree
var g
func _initialize():run.call_deferred()
func tap(key):
 g.queue_redraw()
 await process_frame
 await process_frame
 for b in g.buttons:
  if b[1]==key:
   var at=b[0].get_center()
   g.touch(0,at,true)
   g.touch(0,at,false)
   return
 assert(false,"No "+key+" in "+g.page)
func run():
 g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.disk.path="user://touch25"
 g.run.s.sound=false
 g.screen=Vector2(960,480)
 g.add("Дерево",200)
 g.go("hub")
 await tap("base")
 await tap("estate")
 await tap("b:plans")
 await tap("b:plan:3")
 assert(g.base.template==3)
 await tap("b:turn")
 var cell=g.base.start+Vector2(80,80)
 g.touch(0,cell,true)
 g.touch(0,cell,false)
 assert(g.base.anchor==42)
 await tap("b:confirm")
 assert(g.extra.blocks["42"].name=="Вольер")
 await tap("b:move")
 g.touch(0,cell*1.5,true)
 g.touch(0,cell*1.5,false)
 assert(not g.extra.blocks.has("42"))
 await tap("estate")
 await tap("shelter")
 await tap("estate")
 assert(g.page=="estate")
 g.go("hub")
 await tap("plot:open")
 await tap("plot:go")
 g.hero=g.story.spot
 await tap("plot:inspect")
 await tap("plot:claim")
 assert(g.story.index()==1)
 print("PASS touch navigation, construction, moving, field objective and reward")
 quit()
