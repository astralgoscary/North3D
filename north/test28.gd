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
 g.disk.path="user://shortcut28"
 g.run.s.sound=false
 assert(g.ui.REAL.size()+g.ui.MATERIALS.size()==72)
 for recipe in g.life.recipes:assert(g.ui.photos.has(recipe[0]),recipe[0])
 for rect in g.ui.photos.values():assert(Rect2(Vector2.ZERO,g.ui.GEAR.get_size()).encloses(rect))
 for size in [Vector2(960,480),Vector2(1066,480),Vector2(960,540),Vector2(960,720)]:
  g.screen=size
  g.go("settings")
  await tap("shortcuts")
  await tap("bind:reset")
  await tap("slot:0")
  await tap("bind:pets")
  await tap("slot:1")
  await tap("bind:base")
  assert(g.ui.shortcuts()==["pets","base","map"])
  await tap("slot:2")
  await tap("bind:tasks")
  for i in g.buttons.size():
   var rect=g.buttons[i][0]
   assert(Rect2(Vector2.ZERO,size).encloses(rect))
   for j in i:assert(not rect.intersects(g.buttons[j][0]))
  await tap("settings")
  g.extra.compact=true
  g.go("")
  await tap("pets")
  assert(g.page=="pets")
  g.extra.compact=false
  g.go("")
  await tap("tasks")
  assert(g.page=="tasks")
  g.extra.shortcuts=["bad"]
  assert(g.ui.shortcuts()==["bag","map","base"])
 print("PASS 72 illustrations and shortcut buttons across four layouts")
 quit()
