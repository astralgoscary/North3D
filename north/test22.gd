extends SceneTree
var g
func _initialize():run.call_deferred()
func draw():
 g.queue_redraw()
 await process_frame
 await process_frame
func center(k):
 for b in g.buttons:
  if b[1]==k:return b[0].get_center()
 assert(false,"Missing button "+k)
func tap(k):
 var p=center(k)
 g.touch(7,p,true)
 g.touch(7,p,false)
func run():
 g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://flow22"
 g.set_process(false)
 g.run.s.sound=false
 for link in g.ui.links:
  g.go("hub")
  await draw()
  tap(link)
  assert(g.page==link,link)
  await draw()
 g.base.selection=0
 g.extra.blocks["0"]={"name":"Сундук","hp":100,"tier":1,"stock":{},"rot":0,"time":0}
 g.go("chest")
 g.add("Камень",5)
 await draw()
 tap("b:in:Камень")
 assert(g.bag["Камень"]==0)
 await draw()
 tap("b:out:Камень")
 assert(g.bag["Камень"]==5)
 g.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 assert(g.page=="base")
 print("PASS 16 hub destinations, chest round-trip")
 g.go("hub")
 await draw()
 tap("settings")
 await draw()
 assert(g.page=="settings")
 for key in ["steady","big_notice","numbers","lock_on","hold_pick","sound"]:
  tap("opt:"+key)
  var save=g.disk.read().extra
  if key!="sound":assert(save[key]==g.extra[key])
  if key in ["lock_on","hold_pick","sound"]:tap("opt:"+key)
 assert(g.extra.steady and g.extra.big_notice and not g.extra.numbers)
 g.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 assert(g.page=="hub")
 await draw()
 tap("tasks")
 await draw()
 g.run.s.daily[0]=10
 var wallet=g.bag.get("Монеты",0)
 tap("ctasks:0")
 g.action("ctasks:0")
 assert(g.bag.get("Монеты",0)==wallet+20)
 tap("craft")
 assert(g.page=="craft")
 print("PASS menu links, back, settings, one daily payout")
 g.go("")
 g.mobs.clear()
 for i in 3:g.resources[i].pos=g.hero+Vector2(i,0)
 await draw()
 var pt=center("take")
 var count=g.resources.size()
 g.touch(9,pt,true)
 for j in 10:g.tick(.05)
 g.touch(9,pt,false)
 for j in 10:g.tick(.05)
 assert(g.resources.size()==count-2)
 print("PASS hold gather and release")
 g.mobs.clear()
 g.run.spawn(g.hero+Vector2(70,-55),-1,0)
 g.run.spawn(g.hero+Vector2(-40,0),-1,1)
 g.view.update(.02)
 var foe=g.mobs[0]
 var p=g.view.cam.unproject_position(g.view.point(foe.pos,1.06*foe.model.scale.y))
 g.touch(3,p,true)
 g.touch(3,p,false)
 assert(g.focus.target==foe and g.focus.choose(110)==foe)
 assert(g.focus.choose(55)==g.mobs[1])
 g.action("unlock")
 g.touch(3,p,true)
 var drag=InputEventScreenDrag.new()
 drag.index=3
 drag.position=p+Vector2.RIGHT*70
 var heading=g.view.heading
 g._input(drag)
 g.touch(3,p,false)
 assert(g.focus.target==null and heading!=g.view.heading)
 g.focus.target=foe
 foe.hp=0
 assert(not g.focus.valid())
 g.mobs.clear()
 g.run.zones.clear()
 g.run.hazard(g.hero,85,.13)
 g.action("dash")
 for i in 3:g.tick(.05)
 assert(g.focus.counter>0 and is_equal_approx(g.focus.bonus(),1.35))
 assert(g.focus.bonus()==1.)
 g.dash_cd=0
 g.action("dash")
 for i in 4:g.tick(.05)
 assert(g.focus.counter==0)
 print("PASS tap target, range fallback, camera swipe, one perfect dodge boost")
 g.sounds.stop()
 await create_timer(.3).timeout
 quit()
