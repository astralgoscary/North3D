extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://beast_checks"
 g.set_process(false)
 var r=g.run
 r.s.sound=false
 assert(g.cfg.mobs.size()==15 and g.cfg.bosses.size()==15 and r.senses.hearing.size()==15)
 assert(r.target()==null)
 r.s.count[0]=12
 assert(g.life.boss_id(g)==0)
 r.s.wins.append(0)
 assert(r.target()==null)
 r.s.count[0]=24
 assert(g.life.boss_id(g)==1)
 r.s.wins=range(10)
 r.s.pumps=range(5)
 assert(r.target()==null)
 g.go("map")
 g.action("cregion:3")
 g.queue_redraw()
 await process_frame
 await process_frame
 for z in 5:
  var id=z+10
  var place=int(g.cfg.lairs[z])
  g.go("map")
  g.action("bossview:"+str(id))
  assert(g.page=="book" and g.ui.zone==z and g.ui.entry==17)
  g.view.update(.02)
  assert(g.view.specimen.elite and g.view.specimen.kind==id)
  g.queue_redraw()
  await process_frame
  await process_frame
  assert(g.buttons.any(func(pair):return pair[1]=="cmap:"+str(place)))
  for j in 18:
   g.action("atlas:"+str(j))
   g.view.update(.016)
   var obj=g.view.specimen
   assert(obj.head.mesh and obj.elbows.size()==2)
   assert(obj.elite==(j in [10,11,17]))
   assert(obj.kind==g.life.book_kind(z,j))
  g.action("cmap:"+str(place))
  assert(g.place==place and r.z()==z)
  g.view.update(.02)
  assert(g.mobs.size()==15)
  r.emit_noise(2000)
  for k in 15:
   var e=g.mobs[k]
   assert(e.kind==k and e.mode=="listen" and e.model.head.mesh)
  var pos=r.target()
  assert(pos!=null and not g.view.land.blocked(g.view.point(pos),.3))
  g.hero=pos
  r.tick(.016)
  var boss=g.mobs.filter(func(e):return e.boss>=0)[0]
  assert(boss.kind==id and boss.boss==id)
  g.view.update(.02)
  assert(boss.model.elite)
  r.ability(boss)
  assert(r.zones.size()==[9,9,10,5,10][z])
  if z==4:assert(g.mobs.back().kind==12 and g.mobs.back().boss==-1)
  r.hit(boss,99000)
  assert(id in r.s.wins and r.target()==null and r.zones.is_empty())
  await process_frame
 print("PASS 75 biome variants, 15 boss previews, 5 lairs and special patterns")
 g.run.s.wins=[]
 g.restore()
 r.load_state()
 assert(r.s.wins==range(15))
 g.mobs.clear()
 g.hero=Vector2(800,800)
 for i in 5:r.spawn(g.hero+Vector2(-50,0),-1,i+10)
 var ally=g.mobs[1]
 ally.hp-=19
 r.ability(g.mobs[0])
 assert(ally.hp==ally.max-4)
 r.ability(ally)
 assert(r.zones.size()==2)
 var before=g.mobs[2].pos
 r.ability(g.mobs[2])
 assert(before!=g.mobs[2].pos)
 g.invul=0
 g.life.s.energy=100
 r.ability(g.mobs[3])
 assert(g.life.s.energy==82)
 r.ability(g.mobs[4])
 assert(r.zones.back().r==111)
 print("PASS 5 new mob behaviors, boss saves and legacy progression")
 quit()
