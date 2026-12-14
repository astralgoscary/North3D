extends SceneTree

func _initialize():run.call_deferred()

func run():
 var scene=load("res://World.tscn")
 var g=scene.instantiate()
 root.add_child(g)
 g.disk.path="user://inventory_regression_"+str(OS.get_process_id())
 g.set_process(false)
 g.run.s.sound=false
 var kit=g.kit
 g.bag={"Дерево":99*29,"Ягоды":94}
 kit.s.reserve["Ягоды"]=80
 g.go("bag")
 g.action("kit:filter:5")
 kit.rows()
 g.action("kit:reserve")
 assert(g.bag["Ягоды"]==99 and kit.s.reserve["Ягоды"]==75 and kit.used()==30)
 g.action("kit:reserve")
 assert(g.bag["Ягоды"]==99 and kit.s.reserve["Ягоды"]==75)
 print("PASS partial reserve withdrawal at full capacity")

 g.bag={"Вода":1,"Ягоды":109,"Дерево":1}
 g.action("kit:filter:0")
 kit.rows()
 g.action("kit:slot:2")
 g.action("kit:split")
 assert(kit.piles("Ягоды")==[99,5,5])
 g.add("Ягоды",3)
 assert(kit.piles("Ягоды")==[99,5,8])
 kit.rows()
 g.action("kit:sort")
 kit.rows()
 assert(kit.selected=="Ягоды" and kit.selected_stack==3)
 g.action("kit:reserve")
 assert(kit.s.reserve["Ягоды"]==80 and g.bag["Ягоды"]==107)
 assert(kit.piles("Ягоды")==[99,8])
 print("PASS selected stack split, refill, sorting and deposit")

 g.bag={"Рюкзак":1,"Дерево":99*29,"Вода":1,"Ягоды":1}
 g.action("kit:sort")
 g.action("kit:filter:0")
 kit.rows()
 g.action("kit:scroll")
 assert(kit.offset==30 and kit.selected=="Вода")
 g.action("kit:consume")
 kit.rows()
 assert(kit.offset==30 and kit.selected_stack==30 and kit.selected=="Ягоды")
 g.action("kit:discard")
 g.bag["Ягоды"]=0
 kit.rows()
 assert(kit.offset==0 and not kit.discard)
 print("PASS second page selection and discard cancellation")

 g.bag={"Монеты":99*31}
 kit.stash_extra()
 assert(kit.used()==30 and kit.s.reserve["Монеты"]==99)
 g.bag={"Ягоды":16}
 kit.rows()
 g.action("kit:split")
 g.store()
 var h=scene.instantiate()
 root.add_child(h)
 h.set_process(false)
 h.disk.path=g.disk.path
 h.restore()
 h.kit.init(h)
 assert(h.kit.piles("Ягоды")==[8,8] and h.kit.s.reserve["Ягоды"]==80)
 for suffix in [".json",".bak"]:
  DirAccess.remove_absolute(g.disk.path+suffix)
 print("PASS overflow and save round trip")
 quit()
