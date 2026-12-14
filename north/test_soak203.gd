extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.run.s.sound=false
 g.go("")
 g.disk.path="user://soak19"
 g.set_process(false)
 seed(12)
 var causes={}
 var respawns=0
 for i in 18000:
  if i%120==0:
   g.radio.advance(12)
   await process_frame
  if i%18000==0:print("At ",i," kills ",g.kills," deaths ",respawns)
  g.axis=Vector2.RIGHT.rotated(i*.022)
  g.held=1
  if g.run.danger_time()<.36 and g.dash_cd<=0:
   g.axis=Vector2.ZERO
   g.action("dash")
  g.tick(.1)
  if i%35==0:g.gather()
  if i%50==0:
   g.life.consume(g,"Ягоды")
   if g.life.s.water<60:g.life.consume(g,"Вода")
   if g.hp<45:g.action("quick")
   if g.bag.get("Детали",0)>40:g.run.act("lab:0")
  if g.page=="dead":
   var reason=g.extra.defeat.reason
   causes[reason]=causes.get(reason,0)+1
   respawns+=1
   g.action("new")
  assert(g.mobs.size()<=40)
 print("Sim 30 min kills=",g.kills," deaths=",respawns," xp=",g.life.s.xp)
 print(causes)
 quit()
