extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://work15"
 g.run.s.sound=false
 g.set_process(false)
 var l=g.life
 var s=l.s
 g.add("Дерево",180)
 for j in 6:
  g.base.chosen=g.base.cost.keys().find(l.config.stations[j])
  g.base.put(g,j)
  g.base.act(g,"use")
  assert(g.page=="craft" and l.station==j)
  await process_frame
 g.add("Кожа",4)
 g.add("Ткань",12)
 l.craft(g,20)
 assert(s.queue.is_empty())
 g.add("Монеты",100)
 l.selected=20
 g.action("work:buy")
 assert(l.known(g,l.recipes[20]) and g.bag["Монеты"]==65)
 g.action("work:buy")
 assert(g.bag["Монеты"]==65)
 assert(l.discover(g)=="Рагу")
 print("PASS 6 stations, unlock and cache")
 for j in [20,20,7]:
  l.craft(g,j)
 assert(s.queue[1][4]==s.queue[0][0] and s.queue[2][0]<s.queue[0][0])
 s.queue[2][0]=0
 s.queue.append([1,"Фляга"])
 g.store()
 var h=load("res://World.tscn").instantiate()
 root.add_child(h)
 h.set_process(false)
 h.disk.path=g.disk.path
 h.restore()
 h.run.load_state()
 h.kit.init(h)
 h.radio.init(h)
 h.life.finish(h)
 assert(h.life.s.queue.size()==2 and h.bag["Уголь"]==1 and h.bag["Фляга"]==1)
 h.restore()
 h.life.finish(h)
 assert(h.bag["Уголь"]==1)
 print("PASS sequential and concurrent orders, offline legacy output once")
 g.place=5
 l.thermal(g,130)
 assert(s.temperature < -80 and g.hp<100)
 for job in s.queue:job[0]=0
 l.finish(g)
 l.thermal(g,40)
 assert(s.temperature==0 and g.bag["Термокуртка"]==2)
 g.kit.selected="Термокуртка"
 g.kit.act("equip")
 var fabric=g.bag["Ткань"]
 l.scrap(g,20)
 assert(g.bag["Термокуртка"]==2)
 l.scrap(g,20)
 assert(g.bag["Термокуртка"]==1 and g.bag["Ткань"]==fabric+2)
 print("PASS temperature, clothing, salvage")
 quit()
