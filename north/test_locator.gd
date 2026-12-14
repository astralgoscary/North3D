extends SceneTree
var g
func _initialize():run.call_deferred()
func redraw(shot=""):
 g.view.update(.025)
 g.queue_redraw()
 await process_frame
 await process_frame
 if shot!="" and DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("user://"+shot+"21.png")
func tap(key):
 var found=g.buttons.filter(func(b):return b[1]==key)
 assert(found.size()>=1,key)
 var at=found.back()[0].get_center()
 g.touch(10,at,true)
 g.touch(10,at,false)
func run():
 g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.disk.path="user://locator_test"+str(OS.get_process_id())
 g.run.s.sound=false
 g.run.s.step=7
 g.run.s.count[0]=13
 var l=g.locator
 g.go("map")
 await redraw("Map")
 tap("local")
 assert(g.page=="local")
 await redraw("Local")
 tap("track:cache")
 assert(g.page=="" and l.current()=="cache")
 await redraw("Guide")
 tap("local")
 await redraw("Trail")
 tap("track:off")
 assert(l.current()=="")
 g.go("local")
 await redraw()
 var v=Vector2(670,660)
 for i in 20:
  if not g.view.land.blocked(g.view.point(v),.33):break
  v.x+=30
 g.touch(2,l.plot(v),true)
 assert(l.point("pin").distance_to(v)<1)
 await redraw()
 tap("")
 assert(g.page=="" and g.disk.read().extra.bearing.kind=="pin")
 g.hero=v
 l.tick()
 assert(l.current()=="")
 g.hero=Vector2(800,800)
 l.select("cache")
 g.hero=g.radio.cache_pos
 g.radio.field(.01)
 l.tick()
 assert(l.current()=="" and not g.radio.has_cache())
 print("PASS map taps, pin placement, persistence, arrival and cache removal")
 g.run.s.wins=range(10)
 g.run.s.pumps=range(5)
 g.run.s.grave={"place":1,"items":{"Дерево":2},"until":Time.get_unix_time_from_system()+300,"x":625,"y":961}
 g.go("local")
 await redraw()
 tap("track:grave")
 assert(g.place==1 and l.point("grave")==Vector2(625,961))
 g.hero=l.point("grave")
 g.tick(.01)
 assert(l.current()=="" and g.bag["Дерево"]==2)
 if DisplayServer.get_name()!="headless":
  quit()
  return
 for i in 40:
  g.action("cmap:"+str(i))
  assert(g.place==i)
  g.go("local")
  await redraw()
  l.track(g.radio.cache_pos)
  assert(l.path.size()>1)
  for j in range(1,l.path.size()):
   assert(not l.grid.is_point_solid(l.cell(l.path[j])))
   assert(l.path[j].distance_to(l.path[j-1])<23)
  l.select("dog")
  assert(l.point("dog")==g.pack.spot)
  for j in 6:
   var k="res"+str(j)
   var p=l.point(k)
   if p==null:continue
   l.select(k)
   assert(l.current()==k)
   var o=l.cached
   g.resources.erase(o)
   l.tick()
   assert(l.cached!=o)
  if i in g.cfg.lairs:
   l.select("boss")
   assert(l.point("boss")!=null)
 print("PASS remote recovery, 40 local maps, resources, animals and 5 lairs")
 quit()
