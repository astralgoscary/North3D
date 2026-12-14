extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.run.s.sound=false
 g.run.s.wins=range(10)
 g.run.s.pumps=range(5)
 g.disk.path="user://trail26"
 var base=g.kit.capacity()
 assert(g.cfg.size==2048)
 var t=g.trail
 for i in 40:
  g.action("cmap:"+str(i))
  assert(g.place==i and g.hero==Vector2(1024,1024))
  assert(not g.view.land.blocked(g.view.point(g.hero),.35))
  assert(g.resources.size()==201 and g.view.land.posts.size()==3)
  for j in 5:assert(g.resources[j].pos.distance_to(g.hero)<g.cfg.reach,str([i,j,g.resources[j].pos]))
  assert(g.resources.any(func(r):return r.pos.x>1600))
  assert(g.resources.any(func(r):return r.pos.y>1600))
  assert(g.resources.all(func(r):return Rect2(0,0,2048,2048).has_point(r.pos)))
  g.go("pets")
  g.action("trail:open")
  if i%2:g.action("trail:right")
  g.action("trail:go")
  assert(t.active())
  g.action("trail:search")
  assert(t.step()==0)
  if i==0:
   g.mobs.clear()
   var distance=g.run.pet.distance_to(t.spot)
   for j in 10:g.tick(.05)
   assert(g.run.pet.distance_to(t.spot)<distance)
   assert(g.locator.cell(Vector2(2030,2030))==Vector2i(126,126))
  for j in 3:
   assert(t.step()==j)
   assert(t.spot.x>1600 or t.spot.y>1600)
   assert(not g.view.land.blocked(g.view.point(t.spot),.35))
   g.locator.track(t.spot)
   var path=g.locator.path
   assert(path.size()>1 and path[-1].distance_to(t.spot)<30,str([i,j,t.spot,path.size()]))
   g.hero=t.spot
   g.action("trail:search")
   if j==0:
    g.action("trail:open")
    g.action("trail:pause")
    assert(not t.active() and t.step()==1)
    g.action("trail:open")
    g.action("trail:go")
  assert(not t.active() and t.step()==3)
  assert(g.disk.read().extra.trails.book[str(i)][0]==3)
  var xp=g.life.s.xp
  g.action("trail:go")
  g.go("")
  g.action("trail:search")
  assert(g.life.s.xp==xp)
  assert(g.kit.capacity()==base+(i+1)/4)
  await process_frame
 assert(t.cleared()==40)
 print("PASS 40 maps 2048x2048, 120 paths to posts, 8040 resources, 10 slots, replay protection")
 quit()
