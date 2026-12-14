extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://artcheck"
 g.run.s.sound=false
 g.set_process(false)
 assert(g.extra.quality==1)
 for q in [2,0,1]:
  g.action("quality")
  assert(g.extra.quality==q and g.view.sun.shadow_enabled==(q>0))
  assert(g.disk.read().extra.quality==q)
 g.add("Дерево",300)
 for j in 13:
  g.base.chosen=j
  g.base.put(g,126+j%7+j/7*40)
 g.run.s.time=13502
 g.fort.s.wave=13560
 g.fort.s.level=3
 g.go("shelter")
 g.view.update(.03)
 assert(g.view.home.objects.size()==13 and g.view.home.stall.visible and g.view.home.raiders.size()==5)
 print("PASS 3 quality presets + storage, 13 buildings, bunker, merchant, raiders")
 g.go("book")
 for z in 5:
  g.ui.zone=z
  for j in 18:
   g.ui.entry=j
   g.view.update(.016)
   assert(g.view.specimen.head.mesh and g.view.specimen.elbows.size()==2)
  await process_frame
 g.go("")
 g.run.s.time=34
 for pet in 4:
  g.run.s.pet=pet
  g.view.update(.016)
  assert(g.view.pet.tail.mesh)
 for j in 18:
  g.view.hero.arm(g.view.f,j)
  assert(g.view.hero.held_prop.mesh)
 print("PASS 75 variants, 15 bosses, 4 companions and 18 props")
 await create_timer(.3).timeout
 quit()
