extends SceneTree
func _initialize():run.call_deferred()
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://new12"
 g.set_process(false)
 g.run.s.sound=false
 g.go("profile")
 g.ui.input.text="Лиса"
 g.action("start")
 assert(g.kit.s.gun==4 and g.bag["Заряды"]==35)
 g.go("profile")
 g.action("start")
 assert(g.bag["Искра"]==1)
 g.add("Детали",450)
 g.action("clab:63")
 assert(g.run.s.tech[63]==0 and g.bag["Детали"]==450)
 g.life.s.xp=120
 assert(g.run.lv()==2)
 g.action("clab:3")
 assert(g.run.s.tech[3]==1)
 g.action("kit:labtab:-1")
 assert(g.kit.lab_tab==9)
 g.life.s.xp=6000
 g.action("clab:63")
 assert(g.run.lv()==50 and g.run.s.tech[63]==1 and g.run.s.tech.size()==80)
 for i in 10:
  g.action("kit:armory:"+str(i))
  assert(g.kit.s.gun==i)
  g.mobs.clear()
  g.run.spawn(g.hero+Vector2(19,0))
  var e=g.mobs.back()
  var ammo=g.bag["Заряды"]
  var prior_kills=g.kills
  assert(g.kit.fight() and e.hp<e.max)
  assert(g.bag["Заряды"]==ammo-g.cfg.weapons[i][5]+6*(int(g.kills/4)-int(prior_kills/4)))
 print("PASS profile, starter, levels, 80 tech entries, 10 classic weapons")
 g.kit.selected="Ягоды"
 g.action("kit:split")
 assert(g.kit.piles("Ягоды").size()==2)
 g.action("kit:belt:1")
 assert(g.kit.s.belt[1]=="Ягоды")
 g.extra.blocks["0"]={"hp":100,"tier":1,"name":"Стена","rot":0,"stock":{},"time":0}
 g.radio.advance(13499)
 assert(g.fort.s.round==0)
 g.radio.advance(1)
 assert(g.fort.s.round==1 and g.extra.blocks["0"].hp==18)
 for j in 3:
  for k in g.fort.costs():g.add(k,g.fort.costs()[k])
  g.action("fortify")
 assert(g.fort.s.level==3)
 g.radio.advance(13500)
 assert(g.fort.s.round==2 and g.extra.blocks["0"].hp==18)
 g.add("Ткань",3300)
 g.go("bag")
 assert(g.kit.used()<=30 and g.kit.s.reserve.size()>0)
 g.store()
 var h=load("res://World.tscn").instantiate()
 root.add_child(h)
 h.disk.path=g.disk.path
 h.restore()
 h.run.load_state()
 h.fort.init(h)
 h.kit.init(h)
 assert(h.extra.nick=="Лиса" and h.kit.s.gun==9 and h.fort.s.level==3 and h.fort.s.round==2 and h.run.s.tech[63]==1)
 print("PASS split, belt, overflow, day 15 damage, bunker, day 30 defense, reload")
 await create_timer(.25).timeout
 quit()
