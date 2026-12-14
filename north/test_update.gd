extends SceneTree
func _initialize():run.call_deferred()
func run():
 var game=load("res://World.tscn")
 var g=game.instantiate()
 root.add_child(g)
 g.disk.path="user://expedition"
 g.set_process(false)
 var t=g.radio
 var s=t.s
 g.run.s.sound=false
 assert(s.time==0 and t.day()==1 and not t.present())
 t.advance(44)
 assert(not t.active())
 t.advance(1)
 assert(t.kind()==0)
 g.hero=g.run.event_pos
 t.field(.1)
 assert(not t.active() and s.signals==10)
 t.advance(855)
 assert(t.day()==2 and not t.present())
 t.advance(3599)
 assert(not t.present() and t.day()==5)
 t.advance(1)
 assert(t.day()==6 and t.present() and t.eta()=="15:00")
 g.go("shelter")
 g.view.update(.01)
 assert(g.view.home.stall.visible)
 g.add("Монеты",1000)
 t.buy(4)
 t.buy(0)
 var cash=g.bag["Монеты"]
 t.buy(0)
 assert(g.bag["Монеты"]==cash)
 g.store()
 var g2=game.instantiate()
 root.add_child(g2)
 g2.disk.path=g.disk.path
 g2.restore()
 g2.run.load_state()
 g2.radio.init(g2)
 assert(g2.radio.present() and g2.bag["Компас"]==1)
 g2.radio.buy(0)
 assert(g2.bag["Монеты"]==cash)
 g2.queue_free()
 t.advance(900)
 g.view.update(.01)
 assert(not t.present() and not g.view.home.stall.visible)
 t.buy(1)
 assert(g.bag["Монеты"]==cash)
 t.advance(3600)
 assert(t.present() and t.visit()==2 and s.buys.is_empty())
 print("PASS 900s day, 4500s visit, 5400s departure, 9000s return, stock save")
 s.wins=range(10)
 s.pumps=range(5)
 for i in 16:
  g.action("cmap:"+str(i))
  assert(g.place==i)
  assert(not g.view.land.blocked(g.view.point(t.cache_pos),.3))
  g.hero=t.cache_pos
  t.field(.1)
  assert(not t.has_cache())
  g.view.update(.01)
  await process_frame
 print("PASS 16 maps and 16 caches")
 for i in 16:
  s.time=45+i*180
  t.begin(i)
  if i>=8 and i!=9:t.progress(i,20)
  elif i in [0,3,4,5,9]:
   for j in 13:
    g.hero=g.run.event_pos
    t.field(1)
  elif i==2:
   var prior=s.scout
   for j in 6:
    g.hero=g.resources[0].pos
    g.gather()
   assert(s.scout==prior+6)
  else:
   for j in 8:
    g.spawn(g.run.event_pos)
    g.run.hit(g.mobs.back(),99999)
  assert(not t.active())
 print("PASS all 16 events")
 s.signals=500
 s.scout=600
 g.life.s.xp=3000
 for i in 3:
  g.action("ctrack:"+str(i))
  g.action("claim")
  assert(s.prizes[i]==50)
  var before=g.bag.duplicate()
  g.action("claim")
  assert(before==g.bag)
 print("PASS 150 levels, no repeat claims")
 g.go("hub")
 var now=s.time
 t.last_ms-=10000
 t.update_time()
 assert(now==s.time)
 g.go("shelter")
 t.last_ms-=1000
 t.update_time()
 assert(s.time>=now+1)
 g.sounds.stop()
 await create_timer(.25).timeout
 quit()
