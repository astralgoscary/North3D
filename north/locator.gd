extends RefCounted
var g
var ui
var box=Rect2()
var cached=null
var keys=["cache","dog","boss","pump","signal","grave"]
var titles=["Тайник дня","Собака","Босс","Качалка","Сигнал","Вещи"]
var icons=["box","pets","book","oil","radio","bag"]
var tones=[Color("d6a7ff"),Color("9ae9ae"),Color("ff876d"),Color("ffbd62"),Color("6fe3ff"),Color("f7f4e8")]
func init(game):
 g=game
 ui=g.ui
 g.extra.merge({"bearing":{}})
func clear():
 g.extra.bearing={}
 cached=null
func grave():
 var v=g.run.s.grave
 return v if not v.is_empty() and v.until>Time.get_unix_time_from_system() else {}
func point(k):
 match k:
  "cache":return g.radio.cache_pos if g.radio.has_cache() else null
  "dog":return g.pack.spot if g.pack.available() else null
  "pump":return null if g.run.z() in g.run.s.pumps else g.run.rig
  "boss":return g.run.target()
  "signal":return g.run.event_pos if g.radio.active() and g.run.event_pos!=Vector2.ZERO else null
  "grave":
   var v=grave()
   if not v.is_empty() and v.place==g.place:return Vector2(v.x,v.y)
  "pin":
   var b=g.extra.bearing
   if b.has("x"):return Vector2(b.x,b.y)
  _:
   if k.begins_with("res"):
    var id=int(k.substr(3))
    if cached!=null and cached.id==id and cached in g.resources:return cached.pos
    var best=INF
    cached=null
    for o in g.resources:
     if o.id!=id:continue
     var d=o.pos.distance_squared_to(g.hero)
     if d<best:
      cached=o
      best=d
    if cached!=null:return cached.pos
 return null
func title(k):
 if k=="pin":return "Метка"
 if k.begins_with("res"):
  var id=int(k.substr(3))
  return g.cfg.items[id] if id<5 else g.cfg.materials[g.place]
 return titles[keys.find(k)]
func color(k):
 return tones[keys.find(k)] if k in keys else ui.MINT
func current():
 var b=g.extra.bearing
 if b.is_empty() or b.place!=g.place:return ""
 return b.kind
func tick():
 var k=current()
 if not k:return
 var p=point(k)
 if p==null or (k=="pin" and p.distance_to(g.hero)<36):
  clear()
  if k=="pin":g.tell("Вы у метки")
  g.store()
func select(k):
 if k=="off":
  clear()
 elif k=="grave" and not grave().is_empty() and grave().place!=g.place:
  var dest=int(grave().place)
  g.run.act("map:"+str(dest))
  if g.place!=dest:return
  g.extra.bearing={"place":dest,"kind":k}
 else:
  if k==current():clear()
  else:
   cached=null
   if point(k)==null:return
   g.extra.bearing={"place":g.place,"kind":k}
 g.store()
 g.go("")
func pin(at):
 if not box.has_point(at):return
 var p=((at-box.position)/box.size*g.cfg.size).clamp(Vector2.ONE*16,Vector2.ONE*(g.cfg.size-16))
 if g.view.land.blocked(g.view.point(p),.33):
  g.tell("Здесь препятствие. Выбери свободное место")
  return
 clear()
 g.extra.bearing={"place":g.place,"kind":"pin","x":p.x,"y":p.y}
 g.store()
func plot(p):
 return box.position+(p/g.cfg.size).clamp(Vector2.ZERO,Vector2.ONE)*box.size
func distance(p):
 return "%d м"%ceili(g.hero.distance_to(p)/32.)
func draw():
 var w=g.screen.x
 var h=g.screen.y
 var size=minf(h-100,w*.43)
 var x=50+size
 var wide=w-x-30
 var bw=(wide-16)/3
 box=Rect2(30,78,size,size)
 ui.heading("Ориентиры",g.cfg.places[g.place])
 ui.button(w-455,7,154,"По следу","trail:open",g.trail.active(),46)
 ui.button(w-289,7,190,"Карта мира","map",false,46)
 ui.tile(28,76,size+4,size+4,Color("102931"),ui.RIM)
 var road=plot(Vector2(31.3*32,0))
 g.rect(road-Vector2(9,0),Vector2(18,size),Color("75829142"))
 for j in 24:g.rect(road+Vector2(0,j*size/24.),Vector2(1,size/48.),Color("ffe3c47a"))
 for at in g.view.land.posts:ui.mark("base",plot(at),21,ui.AMBER)
 for j in range(1,10):
  var a=j*size/10.
  g.draw_line(box.position+Vector2(a,0),box.position+Vector2(a,size),Color("80b9ba23"))
  g.draw_line(box.position+Vector2(0,a),box.position+Vector2(size,a),Color("80b9ba23"))
 for o in g.view.land.obstacles:
  if not is_instance_valid(o[2]):continue
  var center=plot(o[0]*32.)
  var r=o[1]*size*32./g.cfg.size
  g.rect(center-r,r*2,Color("486469") if r.x>2 else Color("428372"))
 if g.trail.active():ui.mark("pets",plot(g.trail.spot),26,ui.AMBER)
 for enemy in g.mobs:
  if g.hero.distance_to(enemy.pos)<510:
   g.draw_circle(plot(enemy.pos),3.1,ui.RED,true,-1,true)
 for v in g.resources:
  if v.id!=0:g.draw_circle(plot(v.pos),1.6,Color("99d6ce70"))
 var origin=plot(g.hero)
 var selected=current()
 var target=point(selected) if selected else null
 if target!=null:
  var dst=plot(target)
  track(target)
  var line=PackedVector2Array([origin])
  for q in path:line.append(plot(q))
  if path.size()>1:
   g.draw_polyline(line,ui.INK,5,true)
   g.draw_polyline(line,color(selected),2,true)
   for j in range(3,path.size(),5):g.draw_circle(plot(path[j]),3,ui.FG,true,-1,true)
  g.draw_arc(dst,18,0,TAU,44,color(selected),2,true)
  if selected not in keys:ui.mark(ui.item_id(title(selected)) if selected!="pin" else "marker",dst,24,ui.MINT)
 g.text_b(Vector2(x,96),"ЦЕЛИ",15,ui.MUTED)
 var loss=grave()
 if not loss.is_empty() and loss.place!=g.place:
  g.label(Vector2(x+93,96),"Вещи  ·  "+g.cfg.places[int(loss.place)]+"  ·  "+g.radio.fmt(loss.until-Time.get_unix_time_from_system()),14,ui.AMBER)
 else:g.label(Vector2(x+wide-217,96),"Коснись схемы для метки",14,ui.MUTED)
 for j in keys.size():
  var k=keys[j]
  var p=point(k)
  var remote=k=="grave" and not grave().is_empty() and p==null
  var col=tones[j] if p!=null or remote else ui.MUTED
  if p!=null:
   var pos=plot(p)
   g.draw_circle(pos,13,ui.INK,true,-1,true)
   ui.mark(icons[j],pos,20,col)
   ui.hot(pos.x-15,pos.y-15,30,30,"track:"+k)
  var left=x+j%3*(bw+8)
  var top=108+70*(j/3)
  ui.tile(left,top,bw,63,ui.PANEL if p!=null or remote else ui.INK,col if selected==k else ui.FAINT)
  ui.mark(icons[j],Vector2(left+22,top+30),24,col)
  g.text_b(Vector2(left+41,top+25),titles[j],15,col)
  var note=["Найден","Найдена","Пока нет","Работает","Нет маяка","Нет потерь"][j]
  if remote:note="Перейти  ›"
  if p!=null:note=distance(p)
  if k=="grave" and p!=null and not loss.is_empty():note+="   "+g.radio.fmt(loss.until-Time.get_unix_time_from_system())
  g.label(Vector2(left+41,top+47),note,14,ui.FG if p!=null else col)
  if p!=null or remote:ui.hot(left,top,bw,63,"track:"+k)
 g.draw_circle(origin,9,ui.INK,true,-1,true)
 g.draw_circle(origin,6,ui.MINT,true,-1,true)
 var dir=Vector2.UP.rotated(-g.view.heading)
 g.draw_colored_polygon(PackedVector2Array([origin+dir*18,origin+dir.rotated(.55)*9,origin+dir.rotated(-.55)*9]),ui.MINT)
 g.text_b(Vector2(x,268),"БЛИЖАЙШИЕ РЕСУРСЫ",15,ui.MUTED)
 var counts=[0,0,0,0,0,0]
 for o in g.resources:counts[o.id]+=1
 for j in 6:
  var left=x+j%3*(bw+8)
  var top=280+j/3*58
  var k="res"+str(j)
  var name=title(k)
  ui.tile(left,top,bw,51,ui.PANEL if counts[j] else ui.INK,ui.MINT if selected==k else ui.FAINT)
  ui.item(name,Vector2(left+21,top+25),23)
  var n=15
  while n>10 and ThemeDB.fallback_font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>bw-42:n-=1
  g.label(Vector2(left+39,top+30),name,n,ui.FG if counts[j] else ui.MUTED)
  if counts[j]:ui.hot(left,top,bw,51,"track:"+k)
 var bottom=maxf(405,box.end.y-53)
 if selected and target!=null:
  ui.button(x,bottom,wide*.43,"Снять метку","track:off",false,53)
 else:
  g.draw_circle(Vector2(x+8,bottom+15),4,ui.MINT)
  g.label(Vector2(x+21,bottom+20),"Вы",14,ui.FG)
  g.draw_circle(Vector2(x+8,bottom+39),4,ui.RED)
  g.label(Vector2(x+21,bottom+44),"Враги поблизости",14,ui.FG)
 ui.button(x+wide*.45,bottom,wide*.55,"На вылазку" if target==null else title(selected)+"  ·  "+distance(target),"",true,53)
func guide():
 var k=current()
 if not k:return false
 var p=point(k)
 if p==null:return false
 var tint=color(k)
 var y=164 if not g.ui.minimal() or g.life.s.rad>0 else (110 if ui.detailed() else 80)
 var x=20 if y==164 else 114
 ui.tile(x,y,202,46,ui.GLASS,tint)
 ui.mark("marker",Vector2(x+21,y+23),22,tint)
 var caption=title(k)+"  ·  "+distance(p)
 g.label(Vector2(x+37,y+29),caption,13 if caption.length()>17 else 15,ui.FG)
 ui.hot(x,y,202,46,"local")
 if g.hero.distance_to(p)>(36. if k=="pin" else 42.):
  var heading=g.hero.direction_to(steer(p))
  g.run.arrow(g.hero+heading*120,tint)
 return true

# One grid per location. Rebuild only after a change in blocking geometry.
var grid=AStarGrid2D.new()
var map_id=-1
var blockers=-1
var from_cell=Vector2i(-1,-1)
var to_cell=Vector2i(-1,-1)
var path=PackedVector2Array()
func cell(v):
 return Vector2i((v/16.).floor()).clamp(Vector2i.ONE,Vector2i.ONE*(int(g.cfg.size/16)-2))
func rebuild():
 var land=g.view.land
 if land.get_instance_id()==map_id and blockers==land.obstacles.size():return
 map_id=land.get_instance_id()
 blockers=land.obstacles.size()
 grid.region=Rect2i(Vector2i.ONE,Vector2i.ONE*(int(g.cfg.size/16)-2))
 grid.cell_size=Vector2(16,16)
 grid.offset=Vector2(8,8)
 grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
 grid.update()
 grid.fill_solid_region(grid.region,false)
 for o in land.obstacles:
  if not is_instance_valid(o[2]):continue
  var low=Vector2i(((o[0]-o[1]-Vector2.ONE*.35)*2.-Vector2.ONE*.5).ceil())
  var high=Vector2i(((o[0]+o[1]+Vector2.ONE*.35)*2.-Vector2.ONE*.5).floor())
  var area=Rect2i(low,high-low+Vector2i.ONE).intersection(grid.region)
  if area.has_area():grid.fill_solid_region(area)
 from_cell=Vector2i(-1,-1)
func track(p):
 rebuild()
 var a=cell(g.hero)
 var b=cell(p)
 if from_cell==a and to_cell==b:return
 from_cell=a
 to_cell=b
 var solid=grid.is_point_solid(a)
 if solid:grid.set_point_solid(a,false)
 path=grid.get_point_path(a,b,true)
 if solid:grid.set_point_solid(a,true)
func steer(p):
 track(p)
 if path.size()<3:return p
 var direction=path[1]-path[0]
 for i in range(2,path.size()):
  if path[i]-path[i-1]!=direction and g.hero.distance_to(path[i-1])>=22:return path[i-1]
 return p
