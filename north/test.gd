extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.go("")
 await process_frame
 await process_frame
 g.touch(1,Vector2(125,g.screen.y-99),true)
 g.axis=Vector2.RIGHT
 var old=g.hero
 g.tick(.1)
 assert(g.hero.x>old.x)
 g.touch(1,old,false)
 g.hero=old
 for i in 5:g.collect(g.resources[0])
 assert(g.bag.values().min()>0)
 for i in 5:
  g.hero=g.mobs[0].pos
  for j in 15:
   if g.kills>i:break
   g.cooldown=0
   g.attack()
 assert(g.kills==5)
 print("PASS 1 ",g.bag)
 g.disk.path="user://test"
 g.life.craft(g,0)
 assert(g.life.s.queue.size()==1)
 g.life.s.queue[0][0]=0
 g.life.finish(g)
 assert(g.bag["Топор"]==1)
 g.life.tick(g,90)
 g.life.consume(g,"Ягоды")
 assert(g.life.s.food==100)
 g.store()
 g.store()
 g.bag.clear()
 g.restore()
 assert(g.bag["Топор"]==1)
 for p in ["craft","bag"]:
  g.go(p)
  await process_frame
  await process_frame
 print("PASS 2")
 g.add("Дерево",40)
 g.go("base")
 for i in 5:
  g.base.chosen=i
  g.base.put(g,i)
 g.base.selection=2
 g.base.act(g,"use")
 g.base.transfer(g,"Топор",true)
 g.restore()
 assert(g.base.find(g,2).stock["Топор"]==1)
 g.base.transfer(g,"Топор",false)
 assert(g.bag["Топор"]==1)
 await process_frame
 await process_frame
 g.go("base")
 await process_frame
 await process_frame
 print("PASS 3")
 g.run.load_state()
 for i in 8:
  g.action("cmap:"+str(i))
  assert(g.place==i)
  g.hero=g.run.rig
  g.tick(.05)
  for k in 2:
   var z=g.run.z()
   if z*2+k in g.run.s.wins:continue
   while g.run.s.count[z]<g.cfg.goal[k]:
    g.spawn(g.hero)
    g.run.hit(g.mobs.back(),99999)
   g.hero=g.run.target()
   g.tick(.05)
   var enemy=g.mobs.filter(func(e):return e.boss>=0)[0]
   g.run.ability(enemy)
   g.run.hit(enemy,99999)
  await process_frame
  await process_frame
 assert(g.run.s.wins.size()==10 and g.run.s.pumps.size()==5)
 for p in g.run.pages+["hub"]:
  g.go(p)
  await process_frame
  await process_frame
 g.action("coil:0")
 g.action("clab:0")
 g.action("cpets:2")
 assert(g.run.s.pet==2 and g.run.s.tech[0]==1)
 print("PASS 4 ",g.run.s.wins)
 g.run.s.time=g.fort.period
 g.fort.tick()
 assert(g.base.find(g,0).hp<100)
 g.base.selection=0
 g.base.act(g,"fix")
 assert(g.base.find(g,0).hp==100)
 g.base.chosen=12
 g.add("Дерево",40)
 for i in 3:g.base.put(g,50+i)
 g.run.s.time=2*g.fort.period
 g.fort.tick()
 assert(g.base.find(g,0).hp==100)
 print("PASS 5")
 g.action("claim")
 assert(g.run.s.claimed==50)
 var old_bag=g.bag.duplicate()
 g.action("claim")
 assert(old_bag==g.bag)
 g.store()
 g.restore()
 g.run.load_state()
 assert(g.run.open(4) and g.run.s.pet==2 and g.run.s.claimed==50)
 g.go("")
 await process_frame
 await process_frame
 g.go("pass")
 await process_frame
 await process_frame
 print("PASS 6")
 g.go("title")
 await process_frame
 await process_frame
 g.touch(0,Vector2(200,g.screen.y*.5+110),true)
 assert(g.page=="profile")
 g.ui.input.text="Я"
 g.action("start")
 assert(g.page=="profile")
 g.ui.input.text="Рысь"
 g.action("start")
 assert(g.page=="" and g.extra.nick=="Рысь")
 await process_frame
 await process_frame
 g.touch(0,Vector2(120,g.screen.y-99),true)
 g.touch(1,g.screen-Vector2(95,90),true)
 assert(g.held==1 and g.joy==0)
 g.touch(1,Vector2.ZERO,false)
 assert(g.held==-1 and g.joy==0)
 g.touch(0,Vector2.ZERO,false)
 g.life.s.food=0
 g.hp=.05
 g.tick(.06)
 assert(g.page=="dead")
 g.action("new")
 assert(g.hp>0 and g.life.s.food==100)
 g.store()
 g.store()
 var f=FileAccess.open(g.disk.path+".json",FileAccess.WRITE)
 f.store_string("null")
 f.close()
 assert(g.disk.read().extra.run.claimed==50)
 g.store()
 print("PASS touch, death, backup")
 g.sounds.stop()
 await create_timer(.22).timeout
 for i in 4:
  g.action("look")
  assert(g.run.s.look==(i+1)%4)
  await process_frame
 g.add("Шлем",1)
 g.add("Сапоги",1)
 g.add("Броня",1)
 g.go("shelter")
 await process_frame
 await process_frame
 assert(g.view.home.hero.gear.size()==4)
 g.go("")
 g.view.heading=PI*.5
 g.axis=Vector2.UP
 var before=g.hero
 g.tick(.04)
 assert(g.hero.x<before.x)
 g.action("dash")
 assert(g.dash>0)
 var point=Vector2(7,12)*32
 assert(g.view.land.collide(point)!=point)
 g.go("")
 await process_frame
 await process_frame
 var e=g.mobs[0]
 g.run.hit(e,9999)
 assert(e.model.fall>0)
 g.action("camera")
 assert(g.view.tactical)
 print("PASS 3D movement, camera, dodge, collision, shelter, armor, costumes, defeat")
 g.audio.music.stop()
 g.audio.feet.stop()
 g.sounds.stop()
 await create_timer(.25).timeout
 quit()
