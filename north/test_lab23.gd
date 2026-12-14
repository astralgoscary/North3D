extends SceneTree
var g
func _initialize():run.call_deferred()
func draw():
 g.queue_redraw()
 await process_frame
 await process_frame
func tap(id):
 for b in g.buttons:
  if b[1]==id:
   var p=b[0].get_center()
   g.touch(4,p,true)
   g.touch(4,p,false)
   return
 assert(false,id)
func run():
 g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.disk.path="user://lab23"
 g.set_process(false)
 g.run.s.sound=false
 assert(g.ui.regions.size()==129)
 for k in g.cfg.weapons:assert(g.ui.item_id(k[0])==k[0])
 g.go("lab")
 await draw()
 tap("kit:labindex")
 await draw()
 tap("kit:labgroup:8")
 assert(g.kit.lab_tab==8)
 await draw()
 tap("kit:labready")
 await draw()
 assert(g.ui.lab_available().is_empty())
 g.add("Детали",6)
 g.life.s.xp=840
 await draw()
 assert(g.ui.lab_available().size()==16)
 tap("kit:labtab:1")
 await draw()
 tap("clab:8")
 await draw()
 assert(g.run.s.tech[8]==1 and g.ui.lab_available().is_empty() and g.kit.lab_page==0)
 print("PASS icon set, lab groups, pagination and resource checks")
 g.go("tasks")
 await draw()
 tap("projects")
 await draw()
 assert(g.page=="projects")
 g.action("project:0")
 assert(g.run.s.projects.is_empty())
 g.add("Дерево",8)
 g.base.chosen=g.base.cost.keys().find("Верстак")
 g.base.put(g,33)
 await draw()
 tap("project:0")
 g.action("project:0")
 assert(g.bag["Детали"]==6 and g.disk.read().extra.run.projects==["bench"])
 g.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 assert(g.page=="tasks")
 g.run.s.scout=500
 g.run.s.signals=500
 g.go("pass")
 await draw()
 tap("all_tracks")
 assert(g.ui.awards()==0)
 var bag=g.bag.duplicate()
 g.action("all_tracks")
 assert(g.bag==bag and g.radio.track==0)
 print("PASS engineering milestones, single claim, saved progress and all tracks")
 quit()
