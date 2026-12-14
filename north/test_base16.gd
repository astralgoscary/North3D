extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://base16"
 g.run.s.sound=false
 g.set_process(false)
 var b=g.base
 g.go("base")
 assert(b.grid(b.start)==0 and b.grid(b.start+Vector2(639,319))==199)
 g.action("b:wing")
 assert(b.grid(b.start)==200 and b.grid(b.start+Vector2(639,159))==299 and b.grid(b.start+Vector2(0,160))==0)
 assert(is_equal_approx(b.point(280).distance_to(b.point(0)),1.52))
 g.add("Дерево",450)
 g.action("b:catalog")
 assert(b.grid(b.start)==-1)
 for id in b.cost.size():
  g.action("b:pick:"+str(id))
  b.put(g,281+id)
 b.put(g,300)
 assert(g.extra.blocks.size()==19 and b.find(g,299).name=="Холодильник")
 print("PASS north and south grids, catalog and limits")
 b.selection=286
 g.add("Семена",1)
 g.add("Вода",2)
 var t=b.find(g,286)
 var water=g.bag["Вода"]
 g.action("b:use")
 var deadline=t.time
 g.action("b:use")
 g.action("b:use")
 g.action("b:remove")
 assert(t.watered and t.time==deadline-90 and g.bag["Вода"]==water-1 and b.find(g,286))
 t.time=1
 var berries=g.bag["Ягоды"]
 g.action("b:use")
 assert(t.time==0 and g.bag["Ягоды"]==berries+6 and g.bag["Семена"]==1)
 print("PASS plant, water once and harvest")
 var strength=g.fort.strength()
 g.add("Топливо",2)
 g.action("b:fuel")
 assert(g.life.powered(g) and g.fort.strength()==strength+20)
 b.selection=299
 g.action("b:use")
 g.action("b:use")
 assert(g.bag["Хладогель"]==1 and g.bag["Вода"]==water-2)
 b.selection=297
 var gen=b.find(g,297)
 gen.hp=0
 assert(not g.life.powered(g) and g.fort.strength()==strength)
 g.bag["Дерево"]=0
 g.add("Камень",4)
 g.action("b:fix")
 assert(gen.hp==0 and gen.tier==1)
 g.add("Дерево",2)
 g.action("b:fix")
 assert(g.life.powered(g))
 print("PASS power, fridge cooldown, damage and repair")
 b.selection=285
 g.action("b:use")
 assert(g.disk.read().extra.bed==285)
 g.go("dead")
 g.action("new")
 assert(g.page=="shelter")
 var home=g.view.home
 assert(home.objects.size()==19 and home.pos.distance_to(b.point(285))<1.6)
 home.walk(g.view,.02)
 assert(home.electric.visible)
 g.life.s.power_end=0
 home.walk(g.view,.02)
 assert(not home.electric.visible)
 print("PASS bed, all models and power expiry")
 quit()
