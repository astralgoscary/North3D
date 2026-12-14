extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://colors27"
 g.set_process(false)
 g.run.s.sound=false
 g.extra.nick="Странник Запада"
 var samples=0
 var actions=0
 for theme in 3:
  g.extra.palette=theme
  g.ui.apply_palette()
  assert(g.ui.palette==theme and g.ui.field_ids.size()==24)
  for size in [Vector2(960,480),Vector2(1066,480),Vector2(960,540),Vector2(960,720)]:
   g.screen=size
   for page in ["mastery","garden","trail","story","estate","hub","projects","lab","craft","settings","bag","armory","pass","tasks","shield","base","skills","oil","pets","styles","profile","title","book","radio","local","map","vendor","trade","horde","legal",""]:
    g.go(page)
    g.queue_redraw()
    await process_frame
    await process_frame
    for b in g.buttons:
     assert(Rect2(Vector2.ZERO,size).encloses(b[0]),str([page,theme,size,b]))
     actions+=1
    samples+=1
 print("PASS ",samples," theme/layout pairs, ",actions," button bounds")
 quit()
