extends SceneTree

var g
func _initialize():run.call_deferred()

func redraw():
 g.queue_redraw()
 await process_frame
 await process_frame

func target(x,boss=-1):
 g.run.spawn(g.hero+Vector2(x,0),boss)
 var e=g.mobs.back()
 e.kind=0
 e.hp=1000
 e.max=1000
 return e

func run():
 var scene=load("res://World.tscn")
 g=scene.instantiate()
 root.add_child(g)
 g.disk.path="user://polar_"+str(OS.get_process_id())
 g.set_process(false)
 g.run.s.sound=false
 var k=g.kit
 var a=g.run.s.tech
 assert(k.weapons.size()==18 and a.size()==80 and g.cfg.buff.size()==80)
 g.go("armory")
 g.action("kit:forgepage")
 await redraw()
 assert(g.buttons.any(func(b):return b[1]=="kit:armory:17"))
 g.bag["Детали"]=990
 g.bag["Топливо"]=170
 g.action("kit:armory:10")
 g.action("clab:64")
 assert(k.s.gun==-1 and a[64]==0 and g.bag["Детали"]==990)
 for i in range(10,18):
  var w=k.weapons[i]
  assert(k.weapon(w[0])==i and k.module_index(i)==i+54)
  assert(g.ui.item_id(w[0]) in g.ui.glyphs)
  assert(ThemeDB.fallback_font.get_string_size(w[10],HORIZONTAL_ALIGNMENT_LEFT,-1,13).x<=174)
  assert(g.bold.get_string_size(w[0],HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<=90)
  var before=g.bag["Детали"]
  g.life.s.xp=(k.weapon_level(i)-1)*120
  g.action("kit:armory:"+str(i))
  assert(k.equipped(w[0]) and g.bag["Детали"]==before-w[6])
  g.view.hero.arm(g.view.f,i)
  assert(g.view.f.meshes["hand%d"%i].get_surface_count()==1)
  g.mobs.clear()
  var e=target(50,0 if i==17 else -1)
  var other=target(70)
  var ammo=g.bag.get("Заряды",0)
  g.hp=75
  g.dash_cd=1.
  g.cooldown=0.
  g.attack()
  assert(e.hp<e.max and g.bag.get("Заряды",0)==ammo-w[5])
  match i:
   10,14,16:assert(other.hp<other.max)
   11:assert(g.hp==77)
   12:assert(other.slow>2)
   13:assert(is_equal_approx(g.dash_cd,.8))
   15,17:assert(e.max-e.hp>w[2])
 print("PASS 8 polar relics, unlock levels, unique effects, costs and cached meshes")
 g.go("lab")
 for t in [9,8]:
  g.action("kit:labtab:-1")
  await redraw()
  assert(k.lab_tab==t and g.buttons.any(func(b):return b[1]=="clab:"+str(t*8+7)))
 g.life.s.xp=6000
 g.bag["Детали"]=1800
 for i in range(64,80):
  assert(ThemeDB.fallback_font.get_string_size(g.cfg.buff[i],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x<=264)
  var cost=g.bag["Детали"]
  for j in 6:g.action("clab:"+str(i))
  assert(a[i]==5 and g.bag["Детали"]==cost-90)
 assert(g.bag["Топливо"]==10 and a[36]==0 and a[63]==0)
 for i in range(10,18):assert(k.weapon_power(i)==k.weapons[i][2]+25)
 k.wear("Шлем",10)
 assert(k.s.wear["Шлем"]==5)
 var stock=g.bag["Заряды"]
 g.action("kit:ammo")
 assert(g.bag["Заряды"]==stock+45)
 g.mobs.clear()
 g.action("kit:armory:10")
 var far=target(120)
 far.hp=1
 var wear=k.s.wear["Орбита"]
 g.life.s.energy=60
 k.fight()
 assert(g.life.s.energy==64 and far.hp<=0 and k.s.wear["Орбита"]==wear+.125)
 g.mobs.clear()
 g.action("kit:armory:17")
 var boss=target(66,0)
 var distant=target(440)
 g.run.s.time=g.cfg.day*.79
 k.fight()
 assert(distant.mode=="idle")
 assert(boss.max-boss.hp==roundi((92+25)*1.25*1.4*1.2))
 g.store()
 g.restore()
 g.run.load_state()
 k.init(g)
 assert(k.s.gun==17 and k.forge_tab==1 and g.run.s.tech[79]==5)
 for suffix in [".json",".bak"]:DirAccess.remove_absolute(g.disk.path+suffix)
 print("PASS 16 five-rank technologies, tabs, upgrades, effects and save round trip")
 quit()
