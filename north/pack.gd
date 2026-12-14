extends RefCounted
var cfg=JSON.parse_string(FileAccess.get_file_as_string("res://dogs.json"))
var g
var s
var tab=0
var slot=0
var mate=0
var spot=Vector2.ZERO
var visitor
var visit_id=-1
func init(game):
 g=game
 g.extra.merge({"kennel":{"list":[],"active":-1,"found":{}}})
 s=g.extra.kennel
 s.active=int(s.active)
 for dog in s.list:
  for key in ["breed","sex","level"]:dog[key]=int(dog[key])
  dog.perks=dog.perks.map(func(i):return int(i))
  dog.parents=dog.parents.map(func(i):return int(i))
func active():
 return s.list[s.active] if s.active>=0 else null
func model():
 return 4+active().breed if active() else int(g.run.s.pet)
func perk(id):
 return cfg.perks[id][2] if active() and id in active().perks else 0
func level():
 return active().level if active() else g.run.s.dogs[g.run.s.pet]
func now():return Time.get_unix_time_from_system()
func owned():return 4+s.list.size()
func preview():
 if tab==1:return slot+4
 if tab==2:return 4+parent().breed if parent() else 4+g.place
 return slot if slot<4 else 4+s.list[slot-4].breed
func open():
 tab=0
 slot=s.active+4 if active() else int(g.run.s.pet)
 mate=0
func locate():
 visitor=null
 visit_id=-1
 for i in 24:
  var candidate=g.hero+Vector2.RIGHT.rotated(-1.14+i*2.4)*(155+4*i)
  if not g.view.land.blocked(g.view.point(candidate),.61) and not g.nearest(g.resources,candidate,36):
   spot=candidate
   return
 spot=g.hero
func available():
 return s.found.get(str(g.place),0)!=g.radio.day()
func nearby():
 return available() and g.hero.distance_to(spot)<=cfg.reach
func world(view,dt):
 if not available():
  if is_instance_valid(visitor):visitor.hide()
  return
 if not is_instance_valid(visitor) or visit_id!=g.place:
  visit_id=g.place
  visitor=view.Figure.new()
  view.field.add_child(visitor)
  visitor.dog(view.f,4+g.place)
  visitor.position=view.point(spot)
 visitor.show()
 visitor.pose(dt,g.hero-spot,false,view.time)
func field_ui():
 if not available():return
 var p=g.view.point(spot,1.47)
 if not g.view.cam.is_position_behind(p):
  var screen=g.view.cam.unproject_position(p)
  g.draw_circle(screen,15,g.ui.GLASS,true,-1,true)
  g.ui.mark("pets",screen,21,g.ui.MINT)
 if nearby():
  g.btn(g.screen.x*.5-127,g.screen.y-132,254,"Приручить · %d корма"%cfg.tame,"dog:tame",true,52)
func spend(n):
 if g.bag.get("Корм",0)<n:
  g.tell("Корм есть на рынке и за каждые 3 победы")
  return false
 g.bag["Корм"]-=n
 return true
func add(breed,sex,perks,parents=[]):
 s.list.append({"breed":breed,"sex":sex,"perks":perks,"level":1,"parents":parents,"adult":0 if parents.is_empty() else now()+cfg.grow,"rest":0})
 slot=owned()-1
 tab=0
func parent():
 return s.list[slot-4] if slot>=4 and slot<owned() else null
func adult(d):return d.adult<=now()
func partners():
 var out=[]
 var a=parent()
 if not a or not adult(a):return out
 for i in s.list.size():
  var b=s.list[i]
  if b.sex==a.sex or not adult(b):continue
  if i in a.parents or slot-4 in b.parents:continue
  if a.parents.any(func(j):return j in b.parents):continue
  out.append(i)
 return out
func pair():
 var ids=partners()
 if not g.life.built(g,"Вольер") or ids.is_empty():return
 var idx=ids[mate%ids.size()]
 var a=parent()
 var b=s.list[idx]
 if maxf(a.rest,b.rest)>now():return g.tell("Родители отдыхают")
 if not spend(cfg.breed):return
 var traits=[a.perks.pick_random()]
 var others=b.perks.filter(func(t):return t!=traits[0])
 if others.size():traits.append(others.pick_random())
 var family=[slot-4,idx]
 a.rest=now()+cfg.rest
 b.rest=a.rest
 add([a.breed,b.breed].pick_random(),randi()%2,traits,family)
 g.tell("Родился щенок • "+cfg.breeds[parent().breed][0])
func command(key):
 match key:
  "tame":
   if g.page!="" or not nearby() or not spend(cfg.tame):return
   s.found[str(g.place)]=g.radio.day()
   add(g.place,(g.place+g.radio.day())%2,[int(cfg.breeds[g.place][5])])
   s.active=slot-4
   g.tell(cfg.breeds[g.place][0]+" теперь с тобой")
  "roster":open()
  "atlas":
   tab=1
   slot=g.place
  "den":
   if tab==1 or slot<4:slot=maxi(4,s.active+4) if s.list.size() else 0
   tab=2
   mate=0
  "prev","next":
   var delta=1 if key=="next" else -1
   if tab==2:
    if s.list.size():slot=4+posmod(slot-4+delta,s.list.size())
   else:slot=posmod(slot+delta,cfg.breeds.size() if tab==1 else owned())
   mate=0
  "take":
   if slot<4:
    if g.run.s.dogs[slot]==0:return g.run.act("pets:"+str(slot))
    s.active=-1
    g.run.s.pet=slot
   elif adult(parent()):s.active=slot-4
   else:return g.tell("Щенок ещё растёт")
  "train":
   if slot<4:
    if slot==g.run.s.pet and not active():g.run.act("pets:"+str(slot))
    return
   var d=parent()
   if not adult(d) or d.level>=10:return
   if not spend(2+d.level):return
   d.level+=1
  "build":
   g.base.selection=-1
   g.base.chosen=g.base.cost.keys().find("Вольер")
   g.go("base")
  "mate":mate+=1
  "breed":pair()
  "travel":
   if not g.run.open(int(g.cfg.zone[slot])):return g.tell("Сначала открой этот биом")
   g.run.act("map:"+str(slot))
   return
  _:return
 g.store()
func tag(index):
 var d=s.list[index]
 return "%s  №%d"%["Самка" if d.sex else "Самец",index+1]
func draw():
 var w=g.screen.x
 var ui=g.ui
 var x=w*.49
 var width=w-x-32
 for i in 3:g.btn(26+i*171,10,162,["Отряд","Породы","Вольер"][i],"dog:"+["roster","atlas","den"][i],tab==i,46)
 ui.button(540,10,158,"По следу","trail:open",g.trail.active(),46)
 ui.mark("Корм",Vector2(w-239,33),25,ui.MINT)
 g.label(Vector2(w-218,39),"Корм  %d"%g.bag.get("Корм",0),17,g.WHITE)
 ui.tile(x,81,width,367,ui.GLASS)
 var left=x+19
 var size=width-38
 var index=slot+1 if tab!=2 else maxi(0,slot-3)
 var count=[owned(),cfg.breeds.size(),s.list.size()][tab]
 if count:
  g.btn(26,394,68,"‹","dog:prev")
  g.btn(x-94,394,68,"›","dog:next")
  g.label(Vector2(96,427),"%d  /  %d"%[index,count],18,g.WHITE,x-192)
 var id=preview()
 var classic=id<4
 var breed=cfg.breeds[id-4] if not classic else []
 var name="Вольер" if tab==2 and not s.list.size() else g.cfg.pets[id] if classic else breed[0]
 var d=parent() if tab!=1 else null
 g.text_b(Vector2(left,123),name,24,g.WHITE)
 if tab==1:
  g.label(Vector2(left,165),g.cfg.places[slot],20,g.GOLD)
  var bonus=cfg.perks[int(breed[5])]
  g.label(Vector2(left,214),bonus[0]+"  ·  "+bonus[1],16,ui.MINT)
  g.label(Vector2(left,265),"Ищи значок лапы на радаре.",17,g.WHITE)
  g.label(Vector2(left,297),"Новая встреча каждый игровой день.",16,ui.MUTED)
  g.btn(left,375,size,"На карту","dog:travel",true)
  return
 if tab==2:
  var built=g.life.built(g,"Вольер")
  var ids=partners()
  g.label(Vector2(left,161),tag(slot-4)+"   ·   "+cfg.perks[d.perks[0]][0] if d else "Нужны две взрослые собаки",16,g.GOLD)
  if not built:
   g.label(Vector2(left,218),"Построй или почини вольер на базе.",17,g.WHITE)
   g.btn(left,375,size,"К постройкам","dog:build",true)
  elif not ids.size():
   g.label(Vector2(left,218),"Нет подходящей пары.",18,ui.MUTED)
   g.label(Vector2(left,256),"Нужны самец и самка без близкого родства.",15,g.WHITE)
   g.btn(left,375,size,"Где найти собак","dog:atlas",true)
  else:
   var other=s.list[ids[mate%ids.size()]]
   g.btn(left,188,size,cfg.breeds[other.breed][0]+"  ·  "+tag(ids[mate%ids.size()])+"   ›","dog:mate")
   var wait=maxf(d.rest,other.rest)-now()
   g.label(Vector2(left,282),"Второй родитель  ·  "+cfg.perks[other.perks[0]][0],15,ui.MUTED)
   g.label(Vector2(left,315),"Рост 5 мин   ·   Отдых 15 мин",16,g.WHITE)
   g.btn(left,375,size,"Отдых  "+g.radio.fmt(wait) if wait>0 else "Развести · %d корма"%cfg.breed,"dog:breed",wait<=0)
  return
 var selected=slot==(4+s.active if active() else g.run.s.pet)
 var lv=g.run.s.dogs[id] if classic else d.level
 var young=not classic and not adult(d)
 var note="Уровень %d / 10"%lv if lv else "Спутник ещё не открыт"
 if not classic:note+=("   ·   Самка" if d.sex else "   ·   Самец")+"  №%d"%(slot-3)
 g.label(Vector2(left,160),note,16,ui.MUTED)
 if classic:g.label(Vector2(left,212),g.cfg.petbonus[id],18,ui.MINT)
 else:
  for j in d.perks.size():
   var perk=cfg.perks[d.perks[j]]
   g.label(Vector2(left,204+j*32),perk[0]+"  ·  "+perk[1],16,ui.MINT)
 if young:
  g.label(Vector2(left,293),"Щенок вырастет через "+g.radio.fmt(d.adult-now()),17,g.GOLD)
  g.label(Vector2(left,337),"Родители  №%d  и  №%d"%[d.parents[0]+1,d.parents[1]+1],16,ui.MUTED)
  return
 elif selected:
  g.btn(left,311,size,"Тренировать · %d корма"%(2+lv) if lv<10 else "Высший уровень","dog:train",lv<10)
 elif not classic:g.btn(left,311,size,"Тренировать · %d корма"%(2+lv) if lv<10 else "Высший уровень","dog:train")
 g.btn(left,375,size,"С тобой" if selected else "Открыть · 2 корма" if lv==0 else "Взять с собой","dog:take",not selected and not young)
