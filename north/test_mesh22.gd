extends SceneTree
var seen={}
var tris=0
func _initialize():run.call_deferred()
func audit(node):
 if node is MeshInstance3D and node.mesh is ArrayMesh:
  var mesh=node.mesh
  if not seen.has(mesh):
   var bounds=mesh.get_aabb()
   assert(bounds.position.is_finite() and bounds.size.is_finite())
   assert(bounds.size.length()>0.001 and bounds.size.length()<12)
   assert(mesh.get_surface_count()==1)
   var count=mesh.surface_get_array_index_len(0)
   assert(count>0 and count%3==0)
   tris+=count/3
   seen[mesh]=true
 for child in node.get_children():audit(child)
func run():
 var g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.disk.path="user://north22mesh"
 g.run.s.sound=false
 var f=g.view.f
 var count=0
 for repeat in 2:
  g.go("book")
  for zone in 5:
   g.ui.zone=zone
   for i in 18:
    g.ui.entry=i
    g.view.update(.016)
    audit(g.view.specimen)
   await process_frame
  g.go("pets")
  g.action("dog:atlas")
  for i in 40:
   g.pack.slot=i
   g.view.update(.016)
   audit(g.view.specimen)
  await process_frame
  for outfit in 4:
   var actor=load("res://figure.gd").new()
   g.add_child(actor)
   actor.human(f,-1,0,false,outfit,outfit)
   audit(actor)
   actor.free()
  if repeat==0:count=seen.size()
  else:assert(seen.size()==count)
 print("PASS 90 enemies, 40 dogs, 4 outfits, cached parts=",seen.size()," triangles=",tris)
 seen.clear()
 quit()
