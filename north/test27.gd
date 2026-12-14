extends SceneTree
var g
func _initialize():run.call_deferred()
func tap(key):
 g.queue_redraw()
 await process_frame
 await process_frame
 for b in g.buttons:
  if b[1]!=key:continue
  var at=b[0].get_center()
  g.touch(0,at,true)
  g.touch(0,at,false)
  return
 assert(false,"Missing "+key)
func building(name,hp=100):
 return {"name":name,"hp":hp,"tier":1,"stock":{},"rot":0,"time":0}
func run():
 g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://flow27"
 g.set_process(false)
 g.run.s.sound=false
 g.screen=Vector2(960,480)
 g.go("settings")
 for i in 3:
  await tap("palette")
  assert(g.ui.palette==(i+1)%3 and g.disk.read().extra.palette==g.ui.palette)
 await tap("aids")
 for k in ["smart","prioritize","chain","dodge_help","contrast","details"]:
  var on=g.extra[k]
  await tap("opt:"+k)
  assert(g.disk.read().extra[k]!=on)
  await tap("opt:"+k)
 g.go("")
 for k in ["Аптечка","Бинт","Ягоды"]:g.add(k,3)
 g.action("quick")
 assert(g.bag["Аптечка"]==3)
 for k in ["Ягоды","Бинт","Аптечка"]:
  g.hp=g.max_health()-g.life.effects[k][2]
  g.action("quick")
  assert(g.hp==g.max_health() and g.bag[k]==2)
 g.resources[0].pos=g.hero
 g.extra.bearing={"kind":"res3","place":g.place}
 g.gather()
 assert(g.bag["Вода"]==3 and g.bag["Дерево"]==0)
 for i in 4:g.collect(g.resources[0])
 assert(g.chain_count==0 and g.life.s.xp==20)
 g.extra.bearing={}
 g.go("estate")
 var blocks=g.extra.blocks
 for i in 5:blocks[str(i)]=building("Огород" if i<4 else "Колодец",0 if i==3 else 100)
 await tap("garden")
 g.bag["Семена"]=2
 await tap("b:tend:1")
 assert(g.bag["Семена"]==2 and blocks["0"].time==0)
 g.add("Семена",1)
 await tap("b:tend:1")
 assert(g.bag["Семена"]==0 and blocks["3"].time==0)
 g.bag["Вода"]=0
 await tap("b:tend:0")
 g.action("b:tend:0")
 assert(g.bag["Вода"]==3)
 await tap("b:tend:2")
 for i in 3:
  assert(blocks[str(i)].watered)
  blocks[str(i)].time=1
 var fruit=g.bag["Ягоды"]
 await tap("b:tend:3")
 g.action("b:tend:3")
 assert(g.bag["Ягоды"]==fruit+18 and g.bag["Семена"]==3)
 g.bag["Дерево"]=1
 g.bag["Камень"]=0
 for i in 3:blocks[str(i)]=building("Сундук",0 if i==2 else 100)
 blocks["0"].stock={"Дерево":3}
 blocks["1"].stock={"Камень":4,"Дерево":1}
 blocks["2"].stock={"Дерево":99}
 g.go("craft")
 await tap("work:stock")
 assert(g.life.supply(g,"Дерево")==5)
 g.life.craft(g,0,2)
 assert(g.life.s.queue.is_empty() and blocks["0"].stock["Дерево"]==3 and g.bag["Дерево"]==1)
 blocks["1"].stock["Дерево"]=2
 await tap("work:amount:2")
 await tap("work:order:0")
 assert(g.life.s.queue.size()==2 and blocks["0"].stock.is_empty() and blocks["1"].stock.is_empty())
 assert(blocks["2"].stock["Дерево"]==99)
 g.base.selection=0
 g.go("chest")
 assert(not g.life.from_stock)
 blocks["0"].stock={"Дерево":97,"Монеты":4}
 g.add("Дерево",10)
 g.add("Монеты",20)
 await tap("b:restock")
 assert(blocks["0"].stock["Дерево"]==99 and g.bag["Дерево"]==8 and blocks["0"].stock["Монеты"]==4)
 g.go("tasks")
 await tap("mastery")
 assert(g.run.earned(0) and g.run.earned(4))
 await tap("crank:0")
 g.action("crank:0")
 assert(g.run.grade(0)==1 and g.run.benefit(0)==3)
 await tap("crank:4")
 for i in 6:
  for j in 50:g.run.practice(i)
  for j in 4:g.action("crank:"+str(i))
 assert(g.disk.read().extra.run.grades.map(func(n):return int(n))==[3,3,3,3,3,3] and g.run.available_ranks()==0)
 assert(g.run.benefit(5)==15 and g.run.benefit(3)==12)
 print("PASS 18 ranks, saved benefits and repeat guards")
 print("PASS options, smart heal, priority, streak, farm, storage and atomic batch craft")
 quit()
