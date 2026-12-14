extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://layouts27"
 g.set_process(false)
 g.run.s.sound=false
 g.extra.nick="Сова"
 g.fort.s.level=2
 g.add("Дерево",250)
 g.base.put(g,22)
 for page in ["mastery","garden","trail","story","estate","hub","projects","lab","craft","settings","bag","armory","pass","tasks","shield","base","skills","oil","pets","styles","profile","title","book","radio","local","map","vendor","trade","horde","legal"]:
  g.go(page)
  g.queue_redraw()
  await process_frame
  await process_frame
  for i in g.buttons.size():
   var b=g.buttons[i]
   for j in i:
    var a=g.buttons[j]
    assert(a[0].intersection(b[0]).get_area()<.01,page+" "+str(a[1])+" "+str(b[1]))
 print("PASS no overlapping actions across 31 menus")
 quit()
