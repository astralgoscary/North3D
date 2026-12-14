extends RefCounted
var recipes=JSON.parse_string(FileAccess.get_file_as_string("res://recipes.json"))
var s={"food":100.0,"water":100.0,"energy":100.0,"rad":0.0,"dur":0,"queue":[],"xp":0}
var effects={"Ягоды":[15,4,2],"Вода":[0,40,0],"Морс":[20,45,10],"Паёк":[60,0,15],"Фляга":[0,90,0],"Бинт":[0,0,27],"Аптечка":[0,0,70],"Антирад":[0,0,0]}
func consume(g,key):
 if g.bag.get(key,0)<1 or not key in effects:return
 var a=effects[key]
 g.bag[key]-=1
 s.food=min(100,s.food+a[0])
 s.water=min(100,s.water+a[1])
 s.energy=min(100,s.energy+a[0])
 g.hp=min(g.max_health(),g.hp+a[2]+(4*g.run.s.tech[14] if a[2]>0 else 0))
 if key in ["Аптечка","Бинт","Антирад"]:g.radio.progress(8)
 if key in ["Антирад","Сыворотка"]:s.rad=0
 if (key=="Хладогель" and s.temperature>0) or (key=="Травяной чай" and s.temperature<0):s.temperature=move_toward(s.temperature,0,config.relief)
 g.tell(key+" • использовано")
var config=JSON.parse_string(FileAccess.get_file_as_string("res://industry.json"))
var station=0
var selected=0
var offset=0
var mode=0
var pending=-1
var batch=1
func _init():
 s.merge({"blueprints":[],"temperature":0.0,"power_end":0.0})
 effects.merge(config.food)
func built(g,name):
 for b in g.extra.blocks.values():
  if b.name==name and b.hp>0:return true
 return false
func powered(g):
 return s.power_end>Time.get_unix_time_from_system() and built(g,"Генератор")
func known(g,r):
 return r[4]<=g.run.lv() or r[0] in s.blueprints
func discover(g):
 for r in recipes:
  if not known(g,r):
   s.blueprints.append(r[0])
   return r[0]
 return ""
func jobs(id):
 var out=[]
 for q in s.queue:
  if (int(q[2]) if q.size()>2 else 0)==id:out.append(q)
 return out
func duration(g,r):
 var speed=(1-.05*g.run.s.skills[2])*(1-.06*g.run.s.tech[13])
 if built(g,config.stations[int(r[3])]):speed*=config.acceleration
 speed*=1.-g.run.benefit(3)*.01
 if powered(g):speed*=config.powered
 return maxi(5,ceili(r[1]*speed))
var from_stock=false
func chests(g):
 return g.extra.blocks.values().filter(func(b):return b.name=="Сундук" and b.hp>0)
func supply(g,key):
 var n=g.bag.get(key,0)
 if from_stock:
  for box in chests(g):n+=box.stock.get(key,0)
 return n
func pay(g,key,n):
 var held=mini(n,int(g.bag.get(key,0)))
 g.add(key,-held)
 n-=held
 if n<=0:return
 for box in chests(g):
  var qty=mini(n,int(box.stock.get(key,0)))
  if qty<=0:continue
  box.stock[key]-=qty
  if box.stock[key]==0:box.stock.erase(key)
  n-=qty
  if n==0:return
func limit(g,r,line):
 var count=maxi(0,int(config.capacity)-line.size())
 for k in r[2]:
  count=mini(count,floori(supply(g,k)/float(r[2][k])))
 return count
func completion(g,r,line,amount,now):
 var start=now if line.is_empty() else maxf(now,line.back()[0])
 return start+amount*duration(g,r)
func craft(g,i,amount=1):
 if i<0 or i>=recipes.size() or amount<1 or amount>config.capacity:return
 var r=recipes[i]
 var id=int(r[3])
 if not known(g,r):return g.tell("Сначала открой чертёж")
 if r[4]>0 and not built(g,config.stations[id]):return g.tell("Построй или почини • "+config.stations[id])
 var line=jobs(id)
 if line.size()+amount>config.capacity:return g.tell("В очереди нет места для всей партии")
 for k in r[2]:
  if supply(g,k)<amount*r[2][k]:return g.tell("Не хватает • "+k)
 # Validate the full batch before consuming anything. Keep one entry per job
 # so existing saves, offline completion and daily progress agree.
 for k in r[2]:pay(g,k,int(amount*r[2][k]))
 var start=completion(g,r,line,0,Time.get_unix_time_from_system())
 var seconds=duration(g,r)
 for n in amount:
  s.queue.append([start+seconds,r[0],id,r[5],start])
  start+=seconds
 batch=1
 g.tell("В очереди • %s × %d"%[r[0],amount*r[5]])
 g.store()
func finish(g):
 if s.queue.is_empty():return
 var now=Time.get_unix_time_from_system()
 var done=[]
 for q in s.queue:
  if q[0]<=now:done.append(q)
 if done.is_empty():return
 for q in done:
  s.queue.erase(q)
  g.run.practice(3)
  g.add(q[1],int(q[3]) if q.size()>3 else 1)
  s.xp+=config.xp
  g.run.s.daily[2]+=1
  g.radio.progress(11)
 g.kit.stash_extra()
 g.tell("Готово • "+done[0][1] if done.size()==1 else "Выполнено заказов • %d"%done.size())
 g.store()
func salvage(r):
 var out={}
 for k in r[2]:
  var count=floori(r[2][k]*config.refund/r[5])
  if count>0:out[k]=count
 if out.is_empty() and r[5]==1:out[r[2].keys()[0]]=1
 return out
func scrap(g,i):
 var r=recipes[i]
 var key=r[0]
 if not built(g,config.stations[0]):return g.tell("Для разбора установи верстак")
 if g.kit.equipped(key):return g.tell("Сначала сними предмет")
 var materials=salvage(r)
 if g.bag.get(key,0)<1 or materials.is_empty():return g.tell("Нечего разбирать")
 if pending!=i:
  pending=i
  return
 pending=-1
 g.bag[key]-=1
 if g.bag[key]==0:g.kit.s.wear.erase(key)
 for k in materials:g.add(k,materials[k])
 g.tell("Разобрано • "+key)
 g.store()
func thermal(g,dt):
 var direction=config.climate[g.run.z()]
 if direction<0 and g.kit.equipped("Термокуртка"):direction=0
 var target=direction*100
 var speed=100./(config.thermal_seconds if direction else config.thermal_recovery)
 if direction>0 and g.kit.equipped("Шлем"):speed*=.55
 var prev=abs(s.temperature)
 s.temperature=move_toward(s.temperature,target,dt*speed)
 if abs(s.temperature)>=config.critical:
  if prev<config.critical:g.tell("Перегрев • нужен хладогель" if direction>0 else "Холод • нужен чай или куртка")
  g.hp-=dt*config.drain
  if g.hp<=0:g.fatal_cause="Переохлаждение" if direction<0 else "Перегрев"
 if g.kit.equipped("Защитный костюм"):s.rad=maxf(0.,s.rad-dt)
func irradiate(g,amount):
 if not g.kit.equipped("Защитный костюм"):s.rad=minf(100,s.rad+amount)
func tick(g,dt):
 thermal(g,dt)
 s.food=max(0,s.food-dt/60)
 s.water=max(0,s.water-dt*(1-.1*g.run.s.tech[8])/(74 if g.bag.get("Термос",0)>0 else 37))
 s.energy=clamp(s.energy+dt*(-3 if g.axis.length()>.5 else 9),0,100)
 if g.hp>0 and (min(s.food,s.water)<=0 or s.rad>=100):
  g.hp-=dt*2
  if g.hp<=0:g.fatal_cause="Радиация" if s.rad>=100 else "Обезвоживание" if s.water<=0 else "Голод"
func indices(g):
 var out=[]
 for i in recipes.size():
  var r=recipes[i]
  if mode==1:
   if g.bag.get(r[0],0)>0 and not salvage(r).is_empty():out.append(i)
  elif int(r[3])==station:out.append(i)
 return out
func show_station(g,id):
 batch=1
 station=id
 mode=0
 offset=0
 selected=indices(g)[0]
 pending=-1
func command(g,key):
 var p=key.split(":")
 var i=int(p[1]) if p.size()>1 else 0
 if key!="salvage":pending=-1
 if p[0] in ["mode","next","pick"]:batch=1
 match p[0]:
  "stock":
   if g.page=="craft" and mode==0:from_stock=not from_stock
  "amount":
   if mode==0:batch=clampi(i,1,maxi(1,int(config.capacity)-jobs(station).size()))
  "order":
   if mode==0 and i==selected:craft(g,selected,batch)
  "station":show_station(g,i)
  "pick":selected=i
  "next":
   var list=indices(g)
   offset=offset+5 if offset+5<list.size() else 0
   if list.size():selected=list[offset]
  "mode":
   mode=i if mode!=i else 0
   offset=0
   var list=indices(g)
   if list.size():selected=list[0]
  "buy":
   var r=recipes[selected]
   if known(g,r):return
   if g.bag.get("Монеты",0)<config.price:return g.tell("Чертежи также есть в тайниках")
   g.bag["Монеты"]-=config.price
   s.blueprints.append(r[0])
   g.store()
  "salvage":scrap(g,selected)
  "build":
   g.base.selection=-1
   g.base.chosen=g.base.cost.keys().find(config.stations[0 if mode==1 else station])
   g.go("base")
func draw(g):
 var ui=g.ui
 var w=g.screen.x
 var left=(w-82)*.47
 var x=left+48
 var width=w-x-32
 var name=config.stations[station]
 var ready=built(g,name)
 var line=jobs(station)
 var now=Time.get_unix_time_from_system()
 ui.heading("Мастерская","Ур. %d     •     %d монет     •     %s"%[g.run.lv(),g.bag.get("Монеты",0),"Есть питание" if powered(g) else "Без питания"])
 if mode==0:ui.button(w-317,7,217,"Рюкзак + сундуки" if from_stock else "Только рюкзак","work:stock",from_stock,46)
 for j in 6:
  var dx=(w-60)/6
  ui.button(30+j*dx,68,dx-5,config.stations[j],"work:station:"+str(j),j==station and mode!=1,47)
 var list=indices(g)
 if offset>=list.size():offset=0
 if list.size() and not selected in list:selected=list[offset]
 if mode==2:
  g.text_b(Vector2(32,153),name+"  /  Очередь",21,ui.FG)
  if line.size():g.label(Vector2(w-279,152),"Всё готово через "+g.radio.fmt(maxf(0.,line.back()[0]-now)),16,ui.MINT)
  if not line.size():g.label(Vector2(32,201),"Пока нет заказов",18,ui.MUTED)
  for j in line.size():
   var q=line[j]
   var y=167+j*46
   ui.tile(30,y-2,w-60,43,ui.PANEL,ui.FAINT)
   ui.item(q[1],Vector2(54,y+17),26)
   g.label(Vector2(83,y+23),q[1]+" × %d"%int(q[3] if q.size()>3 else 1),17)
   g.label(Vector2(w-365,y+23),"В работе" if j==0 else "Ожидание",16,ui.MINT if j==0 else ui.MUTED)
   g.label(Vector2(w-184,y+23),"Через "+g.radio.fmt(maxf(0.,q[0]-now)),16,ui.MINT)
   ui.meter(33,y+36,w-72,3,clampf(1-(q[0]-now)/maxf(1,q[0]-q[4]),0,1) if q.size()>4 else 0,ui.MINT)
 elif list.is_empty():
  g.label(Vector2(35,190),"В рюкзаке нет подходящих предметов для разбора.",18)
 else:
  for j in mini(5,list.size()-offset):
   var i=list[offset+j]
   var r=recipes[i]
   var y=126+55*j
   ui.tile(30,y,left,50,ui.PANEL,ui.AMBER if i==selected else ui.FAINT)
   ui.item(r[0],Vector2(58,y+25),29)
   g.text_b(Vector2(86,y+31),r[0],17,ui.FG)
   var note="× %d"%g.bag[r[0]] if mode==1 else ("Ур. %d"%r[4] if not known(g,r) else "%d с"%duration(g,r))
   if mode==0 and known(g,r) and (ready or r[4]<=0) and limit(g,r,line)>0:
    ui.mark("check",Vector2(left-61,y+25),20,ui.MINT)
   g.label(Vector2(25+left-93,y+31),note,16,ui.AMBER if i==selected else ui.MUTED,93)
   ui.hot(30,y,left,50,"work:pick:"+str(i))
  var r=recipes[selected]
  var key=r[0]
  ui.tile(x,126,width,270,ui.PANEL)
  var unlocked=mode==0 and known(g,r) and (ready or r[4]<=0)
  var slots=maxi(0,int(config.capacity)-line.size())
  var available=limit(g,r,line)
  var amount=batch if unlocked else 1
  var output=amount*int(r[5])
  g.text_b(Vector2(x+18,159),("Разбор • "+key) if mode==1 else key+"   × %d"%output,19,ui.FG)
  if unlocked and available>1:
   ui.button(x+width-130,132,118,"Макс.  × %d"%available,"work:amount:"+str(available),false,44)
  var bill=salvage(r) if mode==1 else r[2]
  var j=0
  for k in bill:
   var y=199+30*j
   ui.item(k,Vector2(x+32,y-6),23)
   g.label(Vector2(x+56,y),k,16)
   var have=supply(g,k) if mode==0 else g.bag.get(k,0)
   var stored=have-g.bag.get(k,0)
   if stored>0:g.label(Vector2(x+width-227,y),"+%d в базе"%stored,13,ui.BLUE,100)
   var required=amount*bill[k]
   g.label(Vector2(x+width-133,y),"+ %d"%bill[k] if mode==1 else "%d / %d"%[have,required],16,ui.MINT if have>=required or mode==1 else ui.AMBER,113)
   j+=1
  var action="work:order:"+str(selected)
  var eta=completion(g,r,line,amount,now)-now
  var title="Создать × %d   ·   %s"%[output,g.radio.fmt(eta)]
  var tip="Станция ускоряет работу" if ready else "Базовый рецепт доступен вручную"
  if mode==1:
   if not built(g,config.stations[0]):
    action="work:build"
    title="Построить верстак"
    tip="Для разбора нужен верстак"
   else:
    action="work:salvage"
    title="Подтвердить разбор" if pending==selected else "Разобрать 1 шт."
    tip="Снятое снаряжение можно разобрать"
  elif not known(g,r):
   tip="Бесплатно на ур. %d или в тайнике"%r[4]
   title="Купить чертёж • %d монет"%config.price
   action="work:buy"
  elif r[4]>0 and not ready:
   action="work:build"
   title="К строительству"
   tip="Нужна станция • "+name
  elif key in config.clothing:tip=config.clothing[key]
  elif key=="Травяной чай":tip="Согревает в тундре"
  elif key=="Хладогель":tip="Снимает перегрев"
  var inset=0
  if unlocked and not slots:
   title="Открыть очередь"
   tip="Все места заняты"
   action="work:mode:2"
  elif unlocked:
   if amount>available:title="Не хватает ресурсов"
   if amount>1 or line.size()>0:
    tip="Заказов  %d   ·   %d с на каждый   ·   +%d опыта"%[amount,duration(g,r),amount*config.xp] if amount>1 else "Время до готовности с учётом очереди"
   if from_stock:tip="Сначала расходуется запас из рюкзака"
   var pad=x+17
   ui.button(pad,319,48,"−","work:amount:"+str(amount-1),false,58)
   g.text_b(Vector2(pad+66,355),str(amount),20,ui.FG)
   ui.button(pad+96,319,48,"+","work:amount:"+str(amount+1),false,58)
   inset=156
  g.label(Vector2(x+19,297),tip,16,ui.MUTED)
  ui.button(x+17+inset,319,width-34-inset,title,action,not unlocked or slots==0 or amount<=available,58)
 ui.button(30,408,144,"Ещё  %d / %d"%[1+offset/5,maxi(1,ceili(list.size()/5.))],"work:next",false,50) if list.size()>5 and mode!=2 else ui.button(30,408,144,"Рюкзак","bag",false,50)
 ui.button(184,408,177,"К рецептам" if mode==1 else "Разбор","work:mode:1",mode==1,50)
 ui.button(372,408,206,"К рецептам" if mode==2 else "Очередь  %d / %d"%[line.size(),config.capacity],"work:mode:2",mode==2,50)
 var status="Свободно" if line.is_empty() else line[0][1]+"   "+g.radio.fmt(line[0][0]-now)
 if station==5 and mode==0:ui.button(590,408,w-620,"Заправить • 1 топливо","b:fuel",powered(g),50)
 else:g.label(Vector2(585,440),status,16,ui.MINT,w-610)

# Atlas slots 10 and 11 are linked from existing regional objectives.
func is_boss(slot):
 return slot in [10,11,17]
func book_kind(zone,slot):
 if slot==17:return 10+zone
 if is_boss(slot):return zone*2+slot-10
 return slot if slot<10 else slot-2
func boss_id(g):
 var z=g.run.z()
 var r=g.run.s
 for step in 2:
  var id=z*2+step
  if not id in r.wins:
   return id if r.count[z]>=g.cfg.goal[step] else -1
 if g.place==int(g.cfg.lairs[z]) and not (10+z) in r.wins:return 10+z
 return -1
func boss_point(id):
 if id<10:return Vector2(295,320+950*(id%2))
 return [Vector2(1312,1100),Vector2(235,836),Vector2(756,1370),Vector2(1408,784),Vector2(757,227)][id-10]

func beast_move(g,e):
 var r=g.run
 var h=g.hero
 var aim=e.pos.direction_to(h)
 if aim==Vector2.ZERO:aim=e.facing
 var perp=aim.orthogonal()
 if e.boss>=10:
  match e.boss:
   10:
    # Three branching paths, with a gap between the outer roots.
    for j in range(-1,2):
     for i in 3:r.hazard(e.pos+aim.rotated(j*.77)*(55+62*i),35,.76+i*.23)
   11:
    for i in 8:r.hazard(h+Vector2.RIGHT.rotated(TAU*i/8)*105,41,.85)
    r.hazard(h,81,1.56)
   12:
    for j in range(-2,3):
     r.hazard(h+perp*68*j,39,.85)
     r.hazard(h+aim*68*j,39,1.65)
   13:
    r.slow=maxf(r.slow,1.1)
    for i in range(-2,3):
     r.hazard(h+aim*59*i+perp*(32 if i%2==0 else -32),43,1.25+.18*abs(i))
   14:
    for i in 10:
     r.hazard(h+aim.rotated(i*1.27)*(156-16*i),39,.81+.1*i)
    if g.mobs.size()<40:
     var p=(e.pos+perp*63).clamp(Vector2.ONE*24,Vector2.ONE*(g.cfg.size-24))
     r.spawn(g.view.land.collide(p),-1,12)
  return
 match e.kind:
  10:
   var best=null
   var distance=172.
   for ally in g.mobs:
    if ally==e or ally.boss>=0 or ally.hp>=ally.max:continue
    var d=e.pos.distance_to(ally.pos)
    if d<distance:
     best=ally
     distance=d
   if best:best.hp=minf(best.max,best.hp+15)
  11:
   var path=g.axis.rotated(-g.view.heading).normalized()
   if path==Vector2.ZERO:path=perp
   r.hazard(h,38,.9)
   r.hazard(h+path*84,45,1.18)
  12:
   var side=e.get("flank",1)
   e.flank=-side
   var p=(h+perp*side*64).clamp(Vector2.ONE*20,Vector2.ONE*(g.cfg.size-20))
   var end=e.pos.move_toward(p,104)
   if g.view.land.clear_view(e.pos,end):e.pos=g.view.land.collide(end)
  13:
   if g.invul<=0 and h.distance_to(e.pos)<105:
    s.energy=maxf(0,s.energy-18)
    g.tell("Иссушитель  •  −18 энергии")
  14:
   if h.distance_to(e.pos)<132:r.hazard(e.pos,111,.9)
