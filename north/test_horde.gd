extends SceneTree

func _initialize():run.call_deferred()

func make_game():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.disk.path="user://test_horde"
 g.run.s.sound=false
 return g

func attackers(g):
 return g.mobs.filter(func(e):return e.has("raid"))

func tap(g,key):
 g.queue_redraw()
 await process_frame
 await process_frame
 for pair in g.buttons:
  if pair[1]!=key:continue
  var pos=pair[0].get_center()
  g.touch(2,pos,true)
  g.touch(2,pos,false)
  return
 assert(false,"Не найдена кнопка "+key)

func run():
 var g=make_game()
 g.go("profile")
 g.ui.input.text="Дозор"
 g.action("start")
 g.action("horde")
 await tap(g,"chorde:0")
 var h=g.run.horde
 assert(h.active() and h.s.wave==1 and attackers(g).size()==3)
 g.view.update(.016)
 await tap(g,"horde")
 assert(g.page=="horde")
 await tap(g,"chorde:0")
 assert(attackers(g).size()==3)
 # Fight with the starter equipment, holding the actual field action.
 var first=attackers(g)[0]
 var d=g.hero.distance_to(first.pos)
 g.tick(.05)
 assert(first.pos.distance_to(g.hero)<d)
 g.held=1
 for frame in 200:
  g.tick(.05)
  if h.defeated_count()>0:break
 assert(h.defeated_count()>0)
 var count=attackers(g).size()
 var left=h.s.left
 g.store()
 g.queue_free()
 await process_frame
 g=make_game()
 g.restore()
 g.run.load_state()
 g.fort.init(g)
 g.radio.init(g)
 g.kit.init(g)
 g.farm()
 g.go("")
 h=g.run.horde
 g.tick(.05)
 assert(attackers(g).size()==count and h.s.left<left and h.s.left>left-.1)
 g.action("cmap:1")
 assert(g.place==0 and g.page=="horde")
 g.action("chorde:0")
 g.held=1
 var seen=[]
 var rested=0
 var was_rest=false
 for frame in 3600:
  var wave=h.s.wave
  if wave not in seen:seen.append(wave)
  if h.s.rest>0 and not was_rest:rested+=1
  was_rest=h.s.rest>0
  g.tick(.05)
  if frame%5==0:
   var enemy=g.nearest(attackers(g),g.hero,4000)
   if enemy and enemy.pos.distance_to(g.hero)>120:g.axis=g.hero.direction_to(enemy.pos).rotated(g.view.heading)
   else:g.axis=Vector2.ZERO
  if not h.active():break
 assert(h.s.wins==1 and h.s.losses==0 and rested==2 and seen==[1,2,3],str(h.s))
 assert(g.bag["Монеты"]>=30 and g.bag["Плата"]==1 and attackers(g).is_empty())
 h.finish(true)
 assert(g.bag["Плата"]==1 and g.disk.read().extra.run.horde.wins==1)
 print("PASS field attack, 3/5/7 waves, saved survivors, two breaks, single reward")
 g.held=-1
 g.extra.blocks["0"]={"name":"Стена","tier":1,"hp":100,"rot":0,"stock":{},"time":0}
 g.radio.advance(599)
 g.tick(.05)
 assert(not h.active())
 g.radio.advance(1)
 g.tick(.05)
 assert(h.active() and h.s.cover>0 and h.damage()>0)
 h.s.left=.01
 g.tick(.05)
 var damaged=g.extra.blocks["0"].hp
 assert(h.s.losses==1 and damaged<100 and attackers(g).is_empty())
 g.fort.s.level=3
 g.action("chorde:0")
 g.action("chorde:1")
 assert(not h.active() and h.s.losses==2 and g.extra.blocks["0"].hp==damaged)
 g.action("chorde:0")
 g.hp=0
 g.tick(.05)
 assert(g.page=="dead" and not h.active() and h.s.losses==3)
 print("PASS timed attack, timeout, walls, bunker protection, retreat, death")
 quit()
