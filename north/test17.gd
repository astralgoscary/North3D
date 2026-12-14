extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.disk.path="user://visual17"
 g.run.s.sound=false
 g.extra.nick="Сова"
 var r=g.run
 g.go("")
 g.mobs.clear()
 g.hero=Vector2(800,800)
 r.spawn(Vector2(600,800))
 var e=g.mobs[0]
 e.facing=Vector2.LEFT
 assert(not r.watch(e,200,.01) and e.mode=="idle")
 r.emit_noise(400)
 var goal=g.hero
 assert(e.mode=="listen" and e.last==goal)
 g.hero=Vector2(940,1210)
 assert(not r.watch(e,e.pos.distance_to(g.hero),.1) and e.last==goal and e.pos.x>600)
 e.alert=.01
 r.watch(e,e.pos.distance_to(g.hero),.1)
 assert(e.mode in ["idle","return"])
 e.alert=0.
 e.mode="idle"
 r.watch(e,500,.01)
 assert(e.mode=="patrol")
 g.hero=e.pos+Vector2(160,0)
 e.facing=Vector2.RIGHT
 assert(r.watch(e,160,.01) and e.mode=="hunt")
 assert(not g.view.land.clear_view(Vector2(105,384),Vector2(350,384)))
 assert(g.view.land.clear_view(Vector2(605,800),Vector2(811,800)))
 print("PASS patrol, sound, last known position, cover, sight and return")
 g.view.update(.04)
 var m=g.view.hero
 m.equipment(g.view.f,{"Термокуртка":1,"Защитный костюм":1,"Экзокаркас":1})
 assert(m.gear_state==56 and m.gear.size()==4)
 m.pickup=.46
 m.pose(.22,Vector2.RIGHT,false,0)
 assert(m.body.rotation.x>.5)
 g.action("dash")
 g.view.update(.05)
 assert(m.rush>.35)
 for j in 45:
  m.pose(.03,Vector2.LEFT,true,j*.03)
  assert(m.body.transform.is_finite())
 print("PASS outfit layers, gathering, dash and turns")
 var glyphs={}
 for row in g.life.recipes:
  var glyph=g.ui.item_id(row[0])
  assert(glyph in g.ui.glyphs and glyph!="box" and not glyphs.has(glyph),row[0])
  glyphs[glyph]=true
 assert(g.ui.glyphs.size()*96<=g.ui.atlas.get_height()*8)
 for page in g.ui.links:
  g.go(page)
  g.view.update(.032)
  g.queue_redraw()
  await process_frame
  await process_frame
  assert(g.buttons.size()>0,page)
 print("PASS 32 recipe icons, atlas and 16 menu pages")
 quit()
