extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://bulletin20"
 g.run.s.sound=false
 g.set_process(false)
 var t=g.radio
 assert(t.upcoming()==[0,45.])
 for i in 24:
  t.s.time=45+i*180
  t.begin(i)
  assert(t.upcoming()==[(i+1)%24,180.])
  g.go("radio")
  g.queue_redraw()
  await process_frame
  await process_frame
  for key in ["horde","vendor","shield","pass","map"]:
   var target=g.buttons.filter(func(b):return b[1]==key)
   assert(target.size()==1)
   var pos=target[0][0].get_center()
   assert(g.buttons.filter(func(b):return b[0].has_point(pos)).size()==1)
  t.advance(135)
  assert(not t.active() and t.upcoming()[1]==45)
  g.queue_redraw()
  await process_frame
  await process_frame
  var btn=g.buttons.filter(func(b):return b[1]=="horde")[0]
  g.touch(3,btn[0].get_center(),true)
  assert(g.page=="horde")
 print("PASS 24 live and 24 upcoming bulletins and schedule taps")
 quit()
