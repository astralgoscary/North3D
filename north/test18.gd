extends SceneTree
var g
func _initialize():run.call_deferred()
func redraw():
 g.queue_redraw()
 await process_frame
 await process_frame
func has_key(k):
 return g.buttons.any(func(pair):return pair[1]==k)
func tap(x,y):
 var point=Vector2(x,y)
 g.touch(7,point,true)
 g.touch(7,point,false)
func run():
 g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://minimal18"
 g.run.s.sound=false
 g.set_process(false)
 g.go("")
 g.add("Вода",3)
 await redraw()
 assert(g.ui.minimal() and not g.ui.detailed())
 assert(has_key("kit:field:1") and not has_key("kit:field:0"))
 tap(52,41)
 await redraw()
 assert(not g.ui.minimal() and has_key("base") and has_key("kit:field:0"))
 assert(not g.disk.read().extra.compact)
 tap(52,41)
 g.life.s.water=25
 await redraw()
 assert(g.ui.minimal() and g.ui.detailed() and g.disk.read().extra.compact)
 tap(480,441)
 assert(g.life.s.water>25 and not g.ui.detailed())
 print("PASS minimal and full HUD, threshold, belt, save")
 await redraw()
 tap(864,135)
 assert(g.page=="map")
 g.go("")
 await redraw()
 tap(913,37)
 await redraw()
 assert(g.page=="hub")
 for k in g.ui.links:assert(has_key(k))
 tap(422,431)
 assert(not g.ui.minimal())
 await redraw()
 tap(320,137)
 assert(g.page=="base")
 g.go("shelter")
 await redraw()
 tap(913,37)
 assert(g.page=="")
 print("PASS radar map, menu, preference and shelter controls")
 quit()
