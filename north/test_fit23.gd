extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.disk.path="user://fit23"
 g.run.s.sound=false
 g.extra.nick="Путешественник23"
 var tests=0
 for size in [Vector2(960,480),Vector2(1066,480),Vector2(960,540),Vector2(960,720)]:
  g.screen=size
  for page in ["mastery","garden","trail","story","estate","hub","projects","lab","craft","settings","bag","armory","pass","tasks"]:
   g.go(page)
   g.queue_redraw()
   await process_frame
   await process_frame
   for n in g.buttons.size():
    var b=g.buttons[n]
    assert(Rect2(Vector2.ZERO,size).encloses(b[0]),page+" "+str(b))
    for j in n:
     assert(not g.buttons[j][0].has_point(b[0].get_center()),page+" "+str(b))
    tests+=1
 print("PASS ",tests," touch targets on 4 aspect ratios")
 quit()
