extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.disk.path="user://aurora24"
 var t=g.radio
 var s=g.run.s
 s.sound=false
 s.wins=range(10)
 s.pumps=range(5)
 g.add("Корм",30)
 for i in range(32,40):
  g.action("cmap:"+str(i))
  g.view.update(.02)
  g.hero=g.pack.spot
  g.action("dog:tame")
  assert(g.pack.active().breed==i and g.pack.model()==i+4)
  var id=i-16
  s.time=g.cfg.first_event+id*g.cfg.event
  t.begin(id)
  var initial=g.run.event_pos
  var total=s.total
  var signals=s.signals
  var coins=g.bag.get("Монеты",0)
  var mission=t.defn()
  for j in mission[5].size():
   var step=mission[5][j]
   g.go("")
   g.queue_redraw()
   await process_frame
   await process_frame
   assert(s.mission.phase==j and t.active())
   if j>0:assert(g.disk.read().extra.run.mission.phase==j)
   if step[0] in ["visit","return","hold"]:
    assert(g.run.event_pos!=Vector2.ZERO)
    if step[0]=="return":assert(g.run.event_pos==initial)
    g.hero=g.run.event_pos
    for k in int(step[1]):t.field(1.)
   else:
    for k in int(step[1]):
     match step[0]:
      "kill":t.kill(g.hero)
      "loot":t.progress(2)
      "craft":t.progress(11)
      "dash":t.progress(13)
      "pet":t.progress(14)
  assert(not t.active() and s.total==total+1 and s.signals==signals+10)
  var balance=g.bag.get("Монеты",0)
  assert(balance>=coins+10)
  t.progress(id)
  assert(g.bag.get("Монеты",0)==balance)
  print("PASS ",g.cfg.places[i]," / ",mission[0])
 t.begin(23)
 g.go("map")
 g.action("cmap:32")
 assert(g.run.event_pos==Vector2.ZERO)
 t.advance(136)
 assert(not t.active())
 g.go("map")
 assert(t.map_tab==4)
 g.action("cregion:5")
 assert(t.map_tab==0)
 quit()
