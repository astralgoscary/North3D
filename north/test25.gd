extends SceneTree
func _initialize():run.call_deferred()
func run():
 for branch in 2:
  var g=load("res://World.tscn").instantiate()
  root.add_child(g)
  g.set_process(false)
  g.run.s.sound=false
  g.disk.path="user://flow25"+str(branch)
  for mode in 3:
   g.extra.quality=mode
   g.view.quality()
   assert(g.view.f.mat.get_shader_parameter("material_level")==mode)
  for key in ["grain","detail"]:
   assert(g.view.f.mat.get_shader_parameter(key).get_size()==Vector2(512,512))
  g.go("profile")
  g.ui.input.text="Лиса"
  g.action("start")
  assert(g.page=="story")
  g.action("plot:pause")
  assert(not g.story.active())
  g.story.open()
  g.add("Дерево",100)
  g.add("Корм",5)
  for i in 15:
   assert(g.story.index()==i and g.run.lv()>=i+1)
   var kind=g.story.row()[4]
   print(branch," chapter ",i+1," ",kind)
   g.action("plot:go")
   if kind!="fire":assert(g.place==g.story.here(i))
   if i==4:assert(g.place==8+branch)
   match kind:
    "fire":g.base.put(g,88)
    "dog":
     g.hero=g.pack.spot
     g.action("dog:tame")
    "find":
     g.hero=g.story.spot
     g.action("plot:inspect")
    "hold":
     g.hero=g.story.spot
     for j in 125:g.story.tick(.1)
    "kill":
     for j in int(g.story.row()[5]):
      if g.mobs.is_empty():g.run.spawn(g.hero+Vector2(90,0))
      g.run.hit(g.mobs.back(),99999)
    "loot":
     for j in int(g.story.row()[5]):
      g.hero=g.resources[0].pos
      g.collect(g.resources[0])
   assert(g.story.ready())
   if g.page!="story":g.story.open()
   g.action("plot:"+str(branch) if i in [3,9,14] else "plot:claim")
   assert(g.disk.read().extra.story.chapter==i+1)
  assert(g.story.ended())
  g.action("plot:history")
  assert(g.story.read_at==14)
  g.action("plot:current")
  g.action("plot:supply")
  assert(g.story.state.day==g.radio.day())
  g.restore()
  g.story.init(g)
  assert(g.story.ended() and g.story.state.choices["14"]==branch)
  var before=g.bag.duplicate()
  g.action("plot:supply")
  assert(g.bag==before)
  g.go("estate")
  for id in 6:
   g.action("b:plan:"+str(id))
   for turn in 2:
    var cells=g.base.footprint(id,201)
    assert(cells.size()==g.base.layouts[id][3].size())
    assert(g.base.footprint(id,299).is_empty())
    g.action("b:turn")
   g.go("estate")
  g.action("b:plan:0")
  assert(g.base.template==0)
  var wood=g.bag["Дерево"]
  for cell in [88,99,120]:g.base.put(g,cell)
  assert(g.bag["Дерево"]==wood)
  g.bag["Дерево"]=0
  g.action("b:confirm")
  assert(not g.base.find(g,120))
  g.bag["Дерево"]=wood
  g.action("b:confirm")
  assert(g.bag["Дерево"]==wood-10)
  g.extra.blocks["121"].stock={"Камень":6}
  g.base.selection=121
  g.action("b:move")
  g.base.put(g,122)
  g.base.put(g,124)
  assert(g.extra.blocks["124"].stock["Камень"]==6)
  g.extra.blocks["122"].hp=1
  g.extra.blocks["124"].hp=0
  g.go("estate")
  g.action("b:repairall")
  g.action("b:repairall")
  assert(g.bag["Дерево"]==wood-14 and g.base.damaged(g).is_empty())
  g.free()
 print("PASS story, choices, supply, estate")
 quit()
