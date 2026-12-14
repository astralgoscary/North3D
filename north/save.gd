extends RefCounted
var path="user://north"
var recovered_from=""
static var place_count=JSON.parse_string(FileAccess.get_file_as_string("res://data.json")).places.size()

func number(value):
 return (value is int or value is float) and is_finite(value)

func valid(v):
 if not v is Dictionary or v.get("version")!=1:return false
 for field in ["bag","stats","extra"]:
  if not v.get(field) is Dictionary:return false
 for field in ["hp","kills","place"]:
  if not number(v.get(field)):return false
 if v.hp<=0 or v.kills<0 or v.place<0 or v.place>=place_count or v.place!=floor(v.place):return false
 for count in v.bag.values():
  if not number(count):return false
 for field in ["xp","energy","food","water","rad"]:
  if not number(v.stats.get(field,0)):return false
 if not v.stats.get("queue",[]) is Array:return false
 for field in ["blocks","kit","run","kennel","routes","fort","bearing"]:
  if v.extra.has(field) and not v.extra[field] is Dictionary:return false
 var run=v.extra.get("run",{})
 for field in ["tech","wins","pumps","visited","orders","skills","daily","dogs","count"]:
  if not run.has(field):continue
  if not run[field] is Array:return false
  for n in run[field]:
   if not number(n):return false
 for field in ["step","pet","quest","claimed","time","look"]:
  if not number(run.get(field,0)):return false
 if v.extra.has("kennel"):
  var kennel=v.extra.kennel
  if not kennel.get("list") is Array or not number(kennel.get("active")):return false
  if kennel.active>=kennel.list.size() or kennel.active< -1:return false
  for dog in kennel.list:
   if not dog is Dictionary or not dog.get("parents") is Array or not dog.get("perks") is Array:return false
   for field in ["breed","sex","level"]:
    if not number(dog.get(field)):return false
 return true

func content(suffix):
 var filename=path+suffix
 return FileAccess.get_file_as_string(filename) if FileAccess.file_exists(filename) else ""

func parse(raw):
 var parser=JSON.new()
 return parser.data if parser.parse(raw)==OK else null

func decode(raw):
 if raw.is_empty():return {}
 return unpack(parse(raw))

func unpack(data):
 if not data is Dictionary:return {}
 # Hash the exact serialized text. Parsing and encoding again can change floats.
 if data.get("version")==2:
  var payload=data.get("payload")
  if not payload is String or payload.sha256_text()!=data.get("sha256"):return {}
  data=parse(payload)
 return data if valid(data) else {}

func read():
 recovered_from=""
 for suffix in [".json",".tmp",".bak"]:
  var value=decode(content(suffix))
  if value.is_empty():continue
  if suffix!=".json":
   recovered_from=suffix
   if suffix==".tmp":DirAccess.rename_absolute(path+".tmp",path+".json")
  return value
 return {}

func stage(suffix,raw):
 var f=FileAccess.open(path+suffix,FileAccess.WRITE)
 if not f:return false
 f.store_string(raw)
 f.flush()
 var ok=f.get_error()==OK
 f.close()
 return ok and content(suffix)==raw

func write(v):
 if not valid(v):return false
 var old=content(".json")
 var current=parse(old) if not old.is_empty() else null
 if current is Dictionary and number(current.get("version")) and current.version>2:return false
 var payload=JSON.stringify(v)
 var raw=JSON.stringify({"version":2,"payload":payload,"sha256":payload.sha256_text()})
 # Stage the backup independently. Never replace a good backup with a damaged save.
 if not unpack(current).is_empty():
  if not stage(".bak.tmp",old):return false
  if DirAccess.rename_absolute(path+".bak.tmp",path+".bak")!=OK:return false
 elif not decode(content(".tmp")).is_empty():
  if DirAccess.rename_absolute(path+".tmp",path+".json")!=OK:return false
 if not stage(".tmp",raw):return false
 return DirAccess.rename_absolute(path+".tmp",path+".json")==OK
