extends RefCounted
var g
var target=null
var tap_id=-1
var pending=null
var start=Vector2.ZERO
var counter=0.
var incoming=-1.
var info={}
func init(world):
 g=world
 info=g.cfg.focus
 g.extra.merge({"hold_pick":true,"lock_on":true,"steady":false,"numbers":true,"big_notice":false})
func reset():
 cancel()
 target=null
 counter=0.
 incoming=-1.
func cancel():
 pending=null
 tap_id=-1
func valid():
 if target!=null and (not g.extra.lock_on or not target in g.mobs or target.hp<=0 or g.hero.distance_to(target.pos)>info.max_distance):target=null
 return target!=null
func choose(reach):
 if valid() and target.pos.distance_to(g.hero)<reach:return target
 return g.nearest(g.mobs,g.hero,reach)
func press(id,p):
 if not g.extra.lock_on or g.page!="" or tap_id>=0 or (p.x<g.screen.x*.28 and p.y>g.screen.y*.48):return false
 var closest=INF
 for e in g.mobs:
  if e.pos.distance_to(g.hero)>info.max_distance:continue
  var size=e.model.scale.y if e.has("model") else 1.
  var pos=g.view.point(e.pos,1.06*size)
  var cam=g.view.cam
  if cam.is_position_behind(pos):continue
  var screen_pos=cam.unproject_position(pos)
  var height=clampf(screen_pos.distance_to(cam.unproject_position(g.view.point(e.pos))),25.,76.)
  var offset=(screen_pos-p)/Vector2(maxf(25.,height*.56),height)
  if offset.length_squared()<minf(closest,1.):
   pending=e
   closest=offset.length_squared()
 if pending==null:return false
 tap_id=id
 start=p
 return true
func release(id,p):
 if tap_id!=id:return
 if pending!=null and pending in g.mobs and start.distance_to(p)<info.tap_slop:
  target=null if target==pending else pending
 cancel()
func begin_dash():
 var danger=g.run.danger_time()
 incoming=danger if danger<=info.perfect_window else -1.
func advance(dt):
 counter=maxf(0,counter-dt)
 if incoming>=0.:
  incoming-=dt
  if incoming<=0.:
   incoming=-1.
   if g.hp>0 and g.dash>0 and g.extra.get("guard",0)<=0:
    counter=info.reward_time
    g.run.practice(1)
    g.life.s.energy=minf(100.,g.life.s.energy+6.+g.run.benefit(1))
    g.tone(3)
    g.tell("Точный рывок  ·  Следующий удар +%d%%"%roundi(info.extra_damage*100))
func bonus():
 if counter<=0:return 1.
 counter=0.
 return 1.+info.extra_damage
func draw():
 var ui=g.ui
 if valid():
  var cam=g.view.cam
  var v=g.view.point(target.pos,.12)
  if not cam.is_position_behind(v):
   var ring=PackedVector2Array()
   for j in 33:
    var p=v+Vector3(cos(j*TAU/32.),0,sin(j*TAU/32.))*(.92 if target.boss>=0 else .58)
    if not cam.is_position_behind(p):ring.append(cam.unproject_position(p))
   if ring.size()==33:
    g.draw_polyline(ring,ui.INK,5,true)
    g.draw_polyline(ring,ui.AMBER,2.5,true)
 var enemy=target
 if enemy==null:
  for e in g.mobs:
   if e.boss>=0:
    enemy=e
    break
 if enemy!=null and not g.run.horde.active() and g.run.horde.remaining()>60:
  var x=g.screen.x*.5-150
  var name=g.cfg.bosses[enemy.boss] if enemy.boss>=0 else g.cfg.mobs[enemy.kind][0]
  var tint=ui.AMBER if target!=null else ui.RED
  ui.tile(x,12,264,50,ui.GLASS,Color(tint,.56))
  ui.mark("attack" if target!=null else "book",Vector2(x+22,36),25,tint)
  g.text_b(Vector2(x+42,35),name,15,ui.FG)
  g.label(Vector2(x+199,35),"%d%%"%ceili(enemy.hp*100./enemy.max),14,tint,60)
  ui.meter(x+42,44,207,5,enemy.hp/float(enemy.max),tint)
  if target!=null:ui.hot(x,12,264,50,"unlock")
 if counter>0:
  var origin=Vector2(g.screen.x-99,g.screen.y-94)
  g.draw_arc(origin,61,-PI/2,-PI/2+TAU*counter/info.reward_time,48,ui.MINT,5,true)
