extends SceneTree
func _initialize():run.call_deferred()
func run():
 var scene=load("res://World.tscn")
 var g=scene.instantiate()
 root.add_child(g)
 g.disk.path="user://run19"
 g.run.s.sound=false
 g.set_process(false)
 g.go("legal")
 for j in 3:
  g.action("legal:"+str(j))
  assert(g.ui.notice_view.visible and g.ui.notice_view.text.length()>500)
  await process_frame
 g.go("title")
 assert(not g.ui.notice_view.visible)
 var routes=g.routes
 g.run.s.wins=range(10)
 g.run.s.pumps=range(5)
 assert(g.cfg.places.size()==40 and g.pack.cfg.breeds.size()==40)
 var names={}
 for i in 40:
  g.action("cmap:"+str(i))
  g.view.update(.016)
  assert(g.place==i and not names.has(g.cfg.places[i]))
  names[g.cfg.places[i]]=true
  assert(not g.view.land.blocked(g.view.point(g.radio.cache_pos),.3))
  assert(not g.view.land.blocked(g.view.point(g.pack.spot),.3))
  assert(g.view.land.collide(g.hero)==g.hero)
  g.hero=g.radio.cache_pos
  g.radio.field(.1)
  assert(not g.radio.has_cache())
  var kind=routes.current()
  if kind==6:
   for pos in [Vector2(300,300),Vector2(1300,300),Vector2(300,1300),Vector2(1300,1300)]:
    g.hero=pos
    routes.sector()
  elif kind in [0,4,5]:
   for res in g.resources.duplicate():
    if routes.done(i):break
    if (kind==4 and res.id!=3) or (kind==5 and res.id!=2):continue
    g.hero=res.pos
    g.collect(res)
  elif kind!=2:
   for j in 10:
    if routes.done(i):break
    g.run.hit(g.mobs.back(),99999,kind==3)
  assert(routes.done(i),g.cfg.places[i])
  routes.add(kind,20)
  assert(routes.s.coins==10*(i+1))
  await process_frame
 print("PASS 40 playable maps, spawn and cache access, 40 single-claim routes")
 for tab in 5:
  g.go("map")
  g.action("cregion:"+str(tab))
  g.queue_redraw()
  await process_frame
  await process_frame
  assert(g.buttons.any(func(pair):return pair[1]=="cmap:"+str(tab*8+7)))
 g.go("styles")
 for i in 9:
  g.action("style:next")
  var old=routes.s.coins
  g.action("style:apply")
  assert(routes.s.coins==old)
  g.action("style:apply")
  g.action("style:apply")
  assert(routes.s.coins==old-routes.cfg.paints[i+1][3] and routes.s.paint==i+1)
 assert(routes.s.coins==0)
 var state=g.disk.read()
 g.extra.routes=state.extra.routes
 routes.init(g)
 assert(routes.s.paint==9 and routes.s.owned.size()==10)
 routes.add(routes.current())
 assert(routes.s.coins==0)
 print("PASS map tabs, cosmetics preview and confirmation, save and economy")
 quit()
