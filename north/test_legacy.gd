extends SceneTree
func _initialize():run.call_deferred()
func run():
 var pack=load("res://World.tscn")
 var g=pack.instantiate()
 root.add_child(g)
 g.disk.path="user://migration"
 g.run.s.time=4400
 g.run.s.claimed=10
 g.run.s.tech.resize(8)
 for field in ["nick","kit","fort","lens"]:g.extra.erase(field)
 g.life.s.xp=600
 g.run.s.wins=[0,1]
 g.run.s.pumps=[0]
 g.bag["Детали"]=34
 for field in ["scout","signals","prizes","done","buys","visit","slot","mission","caches","total"]:g.run.s.erase(field)
 g.store()
 g.extra.merge({"nick":"","lens":0})
 g.run.load_state()
 g.radio.init(g)
 g.kit.init(g)
 g.fort.init(g)
 var h=pack.instantiate()
 root.add_child(h)
 h.disk.path=g.disk.path
 h.restore()
 h.run.load_state()
 h.radio.init(h)
 h.kit.init(h)
 h.fort.init(h)
 assert(h.run.s.tech.size()==80 and h.fort.s.level==0 and h.kit.s.gun==-1)
 h.farm()
 assert(h.run.s.claimed==10 and h.radio.level()==10 and h.bag["Детали"]==34)
 h.radio.claim()
 assert(h.bag["Детали"]==34 and h.run.open(1))
 h.radio.advance(100)
 assert(h.radio.present())
 print("PASS legacy save, map unlocks, old pass, visit")
 g.run.s.sound=false
 h.run.s.sound=false
 await create_timer(.26).timeout
 quit()
