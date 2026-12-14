extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://v14_check"
 g.run.s.sound=false
 g.set_process(false)
 g.go("map")
 await process_frame
 await process_frame
 g.touch(1,Vector2(348,421),true)
 assert(g.page=="book" and g.ui.zone==0 and g.ui.entry==10 and g.origin_book=="map")
 g.view.update(.02)
 assert(g.view.booth.visible and g.view.specimen.elite)
 var angle=g.view.specimen.rotation.y
 var previous=g.view.heading
 g.touch(2,Vector2(192,231),true)
 var swipe=InputEventScreenDrag.new()
 swipe.index=2
 swipe.position=Vector2(349,231)
 g._input(swipe)
 g.touch(2,swipe.position,false)
 g.view.update(.02)
 assert(absf(g.view.specimen.rotation.y-angle)>1 and g.view.heading==previous)
 g.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 assert(g.page=="map")
 g.go("profile")
 g.touch(3,Vector2(641,231),true)
 swipe.index=3
 swipe.position=Vector2(713,235)
 g._input(swipe)
 g.touch(3,swipe.position,false)
 g.view.update(.02)
 assert(g.view.turned and g.view.spin>.9)
 g.go("")
 g.run.s.mission={}
 for t in [250,585,735,899]:
  g.run.s.time=t
  g.view.update(.03)
  var alpha=g.view.darkness
  assert(g.view.drift.visible and not g.view.booth.visible)
  if t==250 or t==899:assert(alpha<.01)
  elif t==585:assert(alpha>.2 and alpha<.8)
  else:assert(alpha>.99 and g.view.lamp.visible)
 print("PASS boss card, touch rotation, return to map, profile rotation, night and dawn")
 quit()
