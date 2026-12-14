extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.disk.path="user://dogs18"
 g.run.s.sound=false
 g.go("")
 var p=g.pack
 g.add("Дерево",20)
 g.add("Корм",70)
 var meshes=[]
 for i in 16:
  g.place=i
  g.farm()
  g.view.update(.015)
  assert(is_instance_valid(p.visitor) and p.available())
  assert(not p.visitor.body.mesh in meshes)
  meshes.append(p.visitor.body.mesh)
  g.hero=p.spot
  g.action("dog:tame")
  g.action("dog:tame")
  assert(p.s.list.size()==i+1 and not p.available() and p.model()==i+4)
  assert(p.perk(int(p.cfg.breeds[i][5]))>0)
  g.view.update(.015)
  await process_frame
 print("PASS 16 maps and breeds, 8 perks, daily limit")
 g.go("pets")
 g.action("dog:atlas")
 for i in 16:
  g.action("dog:next")
  g.view.update(.02)
  assert(g.view.specimen.canine)
  await process_frame
 g.action("dog:den")
 var n=g.bag["Корм"]
 g.action("dog:breed")
 assert(g.bag["Корм"]==n)
 g.action("dog:build")
 g.base.put(g,170)
 g.base.act(g,"use")
 assert(g.page=="pets" and p.tab==2)
 p.slot=4
 p.mate=0
 g.action("dog:breed")
 assert(p.s.list.size()==17 and p.parent().perks==[0,1])
 assert(not p.adult(p.parent()) and g.bag["Корм"]==n-4)
 g.action("dog:take")
 assert(p.s.active==15)
 g.go("shelter")
 g.view.update(.03)
 assert(g.view.home.objects.size()==1 and g.view.home.puppy.visible)
 g.go("pets")
 p.slot=4
 g.action("dog:den")
 g.action("dog:breed")
 assert(g.bag["Корм"]==n-4)
 var saved=g.disk.read()
 g.extra.kennel=saved.extra.kennel
 p.init(g)
 p.slot=20
 var pup=p.parent()
 assert(pup.perks==[0,1] and not p.adult(pup))
 pup.adult=0
 assert(not 0 in p.partners() and not 1 in p.partners())
 g.action("dog:roster")
 p.slot=20
 g.action("dog:take")
 g.action("dog:train")
 assert(p.active().level==2 and p.perk(0)==1 and p.perk(1)==5)
 g.run.s.time+=900
 assert(p.available())
 print("PASS kennel, pair selection, parent cooldown, growth, save and inheritance")
 quit()
