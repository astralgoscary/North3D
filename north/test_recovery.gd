extends SceneTree
func _initialize():run.call_deferred()
func make_game():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://recovery201"
 g.run.s.sound=false
 g.set_process(false)
 return g
func run():
 var g=make_game()
 g.extra.nick="Вега"
 g.go("")
 for k in ["Детали","Дерево","Камень","Металлолом","Ткань","Железо"]:g.bag[k]=25
 g.hp=.05
 g.life.s.water=0
 g.hero=Vector2(320,430)
 g.tick(.06)
 assert(g.page=="dead" and g.extra.defeat.reason=="Обезвоживание" and g.bag["Дерево"]==20)
 g.run.death()
 assert(g.bag["Дерево"]==20)
 await process_frame
 await process_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("user://Recovery201.png")
 g.queue_free()
 await process_frame
 g=make_game()
 g.restore()
 g.run.load_state()
 g.go("")
 assert(g.page=="dead" and g.extra.defeat.lost.size()==6)
 g.action("new")
 assert(g.hp==g.max_health() and g.life.s.energy==100 and g.page=="" and not g.extra.has("defeat"))
 g.run.hurt(50)
 assert(g.hp==g.max_health())
 g.hero=Vector2(g.run.s.grave.x,g.run.s.grave.y)
 g.tick(.05)
 assert(g.run.s.grave.is_empty() and g.bag["Дерево"]==25)
 g.mobs.clear()
 for i in 101:g.tick(.05)
 g.run.hurt(50)
 assert(g.hp<g.max_health())
 g.action("new")
 assert(g.hp<g.max_health())
 print("PASS defeat, restart, recover, shield duration, return of items exactly once")
 g.hero=Vector2(800,800)
 g.run.zones.clear()
 assert(g.run.evade(Vector2.RIGHT)==Vector2.RIGHT)
 g.run.hazard(g.hero+Vector2(33,0),52,.9)
 g.run.hazard(g.hero+Vector2(-15,0),45,1.3)
 assert(is_equal_approx(g.run.danger_time(),.9))
 g.view.aim=Vector2.LEFT
 g.dash_cd=0
 g.life.s.energy=0
 g.action("dash")
 assert(g.life.s.energy==0 and g.dash_cd>3.7)
 assert(g.dash_dir.x<.5)
 g.until=0
 g.view.update(.03)
 g.queue_redraw()
 await process_frame
 await process_frame
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("user://Evade202.png")
 for i in 12:g.tick(.02)
 assert(g.run.danger_time()==INF)
 g.dash_cd=0
 g.life.s.energy=0
 g.action("dash")
 assert(g.dash_cd==0)
 g.run.hazard(g.hero,100,.6)
 g.dash_cd=0
 g.axis=Vector2.RIGHT
 g.action("dash")
 assert(g.dash_dir.is_equal_approx(g.axis.rotated(-g.view.heading)))
 print("PASS assisted escape from overlapping hazards, normal and manual dash")
 quit()
