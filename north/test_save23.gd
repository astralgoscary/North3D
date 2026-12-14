extends SceneTree
func _initialize():
 var disk=load("res://save.gd").new()
 disk.path="user://integrity23_"+str(OS.get_process_id())
 var v={"version":1,"bag":{"Ягоды":9},"stats":{"xp":11},"hp":47.25,"kills":8,"place":0,"extra":{"nick":"Север","run":{"tech":[1,0,2]}}}
 assert(disk.read().is_empty())
 assert(disk.stage(".json",JSON.stringify(v)))
 assert(disk.read().bag["Ягоды"]==9)
 v.bag["Ягоды"]=10
 assert(disk.write(v))
 assert(disk.read().bag["Ягоды"]==10 and disk.read().hp==47.25)
 assert(disk.decode(disk.content(".bak")).bag["Ягоды"]==9)
 print("PASS legacy JSON and transparent integrity migration")
 var current=disk.content(".json")
 var tampered=current.replace("Север","Юг")
 assert(current!=tampered and JSON.parse_string(tampered) is Dictionary)
 assert(disk.stage(".json",tampered))
 assert(disk.read().bag["Ягоды"]==9 and disk.recovered_from==".bak")
 assert(disk.write(v))
 assert(disk.decode(disk.content(".bak")).bag["Ягоды"]==9)
 assert(disk.stage(".json",'{"version":1}'))
 assert(disk.read().bag["Ягоды"]==9)
 assert(disk.stage(".json",current.left(current.length()/2)))
 assert(disk.read().bag["Ягоды"]==9)
 print("PASS checksum, missing fields, truncation and retained backup")
 assert(disk.stage(".tmp",current))
 assert(disk.read().bag["Ягоды"]==10 and disk.recovered_from==".tmp")
 assert(disk.content(".json")==current and not FileAccess.file_exists(disk.path+".tmp"))
 assert(disk.stage(".tmp","broken"))
 assert(disk.read().bag["Ягоды"]==10 and disk.recovered_from=="")
 for key in ["place","bag","extra","hp","stats","kills"]:
  var invalid=v.duplicate(true)
  invalid[key]=null
  assert(not disk.write(invalid) and disk.content(".json")==current)
 v.place=10000
 assert(not disk.write(v))
 v.place=0
 assert(disk.stage(".json",'{"version":9}'))
 assert(not disk.write(v) and JSON.parse_string(disk.content(".json")).version==9)
 for suffix in [".json",".tmp",".bak",".bak.tmp"]:
  if FileAccess.file_exists(disk.path+suffix):DirAccess.remove_absolute(disk.path+suffix)
 print("PASS interrupted save, bad input and newer-version overwrite protection")
 quit()
