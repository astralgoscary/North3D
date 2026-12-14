extends RefCounted
var horde=preload("res://horde.gd").new()
var g
var c
var s
var pet=Vector2.ZERO
var timer=0.0
var pet_cd=0.0
var slow=0.0
var seq=0
var zones=[]
var beam=Vector2.ZERO
var rig=Vector2(1240,450)
var event_pos=Vector2.ZERO
var event_id=0
var senses=JSON.parse_string(FileAccess.get_file_as_string("res://senses.json"))
var noise=0.0
var source=Vector2.ZERO
func emit_noise(radius):
 source=g.hero
 noise=senses.pulse
 for e in g.mobs:
  if e.boss>=0 or source.distance_to(e.pos)>radius*senses.hearing[e.kind]:continue
  if e.mode=="hunt" and e.alert>0:continue
  e.mode="listen"
  e.last=source
  e.alert=senses.investigate
  e.erase("side")
func watch(e,d,dt):
 if e.has("raid"):
  e.mode="hunt"
  e.last=g.hero
  e.facing=e.pos.direction_to(g.hero)
  return true
 e.alert-=dt
 var delta=g.hero-e.pos
 var close=d<=senses.near
 var moving=g.axis.length()>senses.walk and d<=senses.steps
 var seen=e.boss>=0 or ((close or (d<=(senses.night_sight if night() else senses.sight) and e.facing.dot(delta.normalized())>senses.cone_cos)) and g.view.land.clear_view(e.pos,g.hero))
 if seen:
  e.mode="hunt"
  e.last=g.hero
  e.alert=senses.memory
  if d>0:e.facing=delta.normalized()
  return true
 if moving and e.mode!="hunt":
  e.mode="listen"
  e.last=g.hero
  e.alert=senses.investigate
 if e.alert<=0 and e.mode in ["hunt","listen","patrol"]:
  e.mode="return"
  e.last=e.home
  e.alert=10.
 if e.mode=="return" and (e.pos.distance_to(e.home)<10 or e.alert<=0):
  e.mode="idle"
  e.alert=senses.idle
 if e.mode=="idle":
  if e.alert>0 or d>620:return false
  e.mode="patrol"
  e.alert=6.
  e.last=(e.home+e.facing.rotated(1.73)*senses.patrol).clamp(Vector2.ONE*16,Vector2.ONE*(c.size-16))
 var pos_delta=e.last-e.pos
 if pos_delta.length()>8:
  e.facing=pos_delta.normalized()
  g.view.land.chase(e,e.last,dt*(.44 if e.mode in ["patrol","return"] else .84))
 elif e.mode in ["hunt","listen"]:
  e.facing=e.facing.rotated(dt*2.3)
 return false
func init(game):
 g=game
 c=g.cfg
 s={"projects":[],"look":0,"grave":{},"sound":true,"claimed":0,"step":0,"wins":[],"pumps":[],"count":[0,0,0,0,0],"tech":[0,0,0,0,0,0,0,0],"pet":0,"dogs":[1,0,0,0],"skills":[0,0,0,0],"quest":0,"visited":[],"taken":{},"day":0,"daily":[0,0,0],"orders":[],"time":0.0}
 g.extra["run"]=s
func load_state():
 s.merge(g.extra.run,true)
 s.merge({"practice":[0,0,0,0,0,0],"grades":[0,0,0,0,0,0]})
 for key in ["wins","pumps","visited","orders","grades","practice"]:
  s[key]=s[key].map(func(i):return int(i))
 for key in ["step","pet","quest","claimed"]:s[key]=int(s[key])
 while s.tech.size()<c.tech.size():s.tech.append(0)
 g.extra.run=s
 horde.init(g)
func z():return int(c.zone[g.place])
func lv():return min(50,1+int(g.life.s.xp/120))
func need(i,l):
 return mini(50,1+int(i*.5)+int(l)*5)
func night():return fmod(s.time,c.day)>c.day*.65
func open(i):return i==0 or (2*i-1 in s.wins and i-1 in s.pumps)
func reset():
 horde.restore_wave=horde.active()
 zones.clear()
 noise=0.0
 event_pos=Vector2.ZERO
 seq=0
 pet=g.hero-Vector2(46,0)
 if not g.place in s.visited:
  s.visited.append(g.place)
  s.scout+=10
 var rng=RandomNumberGenerator.new()
 rng.seed=g.place+361
 for j in 25:
  var v=Vector2(rng.randf_range(30,g.cfg.size-30),rng.randf_range(30,g.cfg.size-30))
  if v.distance_to(g.hero)<140:v.y+=250
  g.resources.append({"id":5,"pos":v})
 # Append after original IDs so that earlier saves keep their harvest timers.
 for j in 66:
  var edge=Vector2(rng.randf_range(1620,g.cfg.size-44),rng.randf_range(36,g.cfg.size-36))
  if j%2:edge=Vector2(edge.y,edge.x)
  if j%3==0:edge=Vector2(rng.randf_range(40,1540),rng.randf_range(40,1540))
  if edge.distance_to(g.hero)<148:edge.x+=245
  g.resources.append({"pos":edge,"id":j%6})
 for i in g.resources.size():g.resources[i].key="%d-%d"%[g.place,i]
 var now=Time.get_unix_time_from_system()
 g.resources=g.resources.filter(func(o):return s.taken.get(o.key,0)<now)
func spawn(at,b=-1,forced=-1):
 var k=b if b>=0 else (forced if forced>=0 else seq%c.mobs.size())
 if forced<0:seq+=1
 var t=c.mobs[k]
 var hp=c.boss_hp+90*b if b>=0 else t[1]*(1+z()*.3)
 g.mobs.append({"pos":at,"home":at,"last":at,"facing":Vector2.RIGHT.rotated(seq*2.4),"mode":"idle","hp":hp,"max":hp,"speed":t[2] if b<0 else 49,"dmg":t[3]+z() if b<0 else 18,"kind":k,"boss":b,"cd":2.0,"alert":senses.idle+.14*(seq%6)})
func target():
 var id=g.life.boss_id(g)
 if id<0:return null
 for e in g.mobs:
  if e.boss>=0:return e.pos
 return g.view.land.collide(g.life.boss_point(id),.6)
func hit(e,n,by_pet=false):
 if not e in g.mobs:return
 if e.boss<0 and e.kind<10:n=roundi(n*(1+.08*s.tech[16+e.kind]))
 var dealt=n*(.85 if z()==2 else 1)
 e.hp-=dealt
 if e.has("raid"):horde.s.hp[e.raid]=maxf(0,e.hp)
 g.view.impact(e,roundi(dealt))
 e.mode="hunt"
 e.last=g.hero
 e.facing=e.pos.direction_to(g.hero)
 e.alert=7
 if e.hp>0:return
 g.mobs.erase(e)
 g.kills+=1
 g.story.progress("kill")
 g.radio.kill(e.pos)
 g.routes.add(1)
 if by_pet:
  practice(2)
  g.routes.add(3)
 g.routes.add(7,(2 if g.pack.model()==0 else 1)+g.pack.perk(6))
 if e.pos.distance_to(rig)<240:g.radio.progress(12)
 g.radio.progress(15)
 s.count[z()]+=1
 s.daily[0]+=1
 g.add("Детали",(2 if g.pack.model()==0 else 1)+g.pack.perk(6))
 if g.pack.perk(4):g.hp=min(g.max_health(),g.hp+g.pack.perk(4))
 g.add("Ткань",1)
 if g.kills%3==0:g.add("Корм",2)
 if g.kills%4==0:g.add("Заряды",6)
 g.life.s.xp+=15
 if e.boss>=0:
  s.wins.append(e.boss)
  zones.clear()
  g.add("Топливо",4)
  g.add("Монеты",40)
  g.life.s.xp+=120
  g.tell("Победа  •  "+c.bosses[e.boss])
  g.store()
 elif e.kind==9:hazard(e.pos,63,.8)
func hazard(at,r,dt):zones.append({"p":at,"r":r,"t":dt,"duration":dt})
func hurt(n,source="Опасная зона"):
 if g.invul>0 or g.extra.get("guard",0)>0 or g.hp<=0:return
 var armor=0
 for key in ["Броня","Шлем","Сапоги"]:
  if g.kit.equipped(key):
   armor+=1
   g.kit.wear(key,1)
 g.tone(2)
 g.hp-=max(1,n-(3 if g.kit.equipped("Экзокаркас") else 0)-s.tech[1]-s.tech[36+z()]-armor-(2 if g.pack.model()==3 else 0)-g.pack.perk(3))
 if g.hp<=0:g.fatal_cause=source
 g.invul=.72
 if z()==1:g.life.s.water=max(0,g.life.s.water-4)
 if z()==3:slow=1.8
 if z()==4:g.life.irradiate(g,5)
func ability(e):
 if e.kind>=10:return g.life.beast_move(g,e)
 var k=e.kind
 var big=e.boss>=0
 if big:
  match k:
   0,2,6,9:
    for i in range(-2,3):hazard(g.hero+Vector2(60*i,0).rotated(k*.6),38+k*2,1+i*.1)
    if k==9 and g.mobs.size()<39:spawn(e.pos)
   1:hazard(e.pos,145,1.4)
   3:
    for i in 3:
     if g.mobs.size()<40:spawn(e.pos+Vector2.RIGHT.rotated(i*2)*70)
   4:e.pos=e.pos.move_toward(g.hero,138)
   5,7:
    for i in 10:hazard(e.pos+Vector2.RIGHT.rotated(i*.628)*110,47,1.1)
    if k==7:slow=1.4
   8:
    slow=2
    hazard(g.hero,80,1.25)
 elif k==3 or k==2:hazard(g.hero,52,1.1)
 elif k==4:e.pos=e.pos.move_toward(g.hero,87)
 elif k==5:
  for m in g.mobs:
   m.alert=6
   m.mode="listen"
   m.last=g.hero
 elif k==9 and e.pos.distance_to(g.hero)<65:hit(e,1000)
func tick(dt):
 var h=g.hero
 if not s.grave.is_empty():
  if s.grave.until<Time.get_unix_time_from_system():s.grave={}
  elif s.grave.place==g.place and h.distance_to(Vector2(s.grave.x,s.grave.y))<55:
   for key in s.grave.items:g.add(key,s.grave.items[key])
   s.grave={}
   g.tell("Потерянные вещи возвращены")
   g.store()
 daily_reset()
 horde.tick(dt)
 g.radio.field(dt)
 if g.place==6:g.life.irradiate(g,dt*.19)
 if not z() in s.pumps and h.distance_to(rig)<65:
  s.pumps.append(z())
  g.add("Нефть",15)
  g.life.s.xp+=60
  g.tell("Качалка запущена • +15 нефти")
  g.store()
 var goal=target()
 if goal!=null and h.distance_to(goal)<196 and g.mobs.size()<40 and not g.mobs.any(func(e):return e.boss>=0):
  spawn(goal,g.life.boss_id(g))
  g.tell(c.bosses[g.mobs.back().boss])
 timer-=dt
 slow-=dt
 noise-=dt
 if timer<=0 and g.mobs.size()<22 and not horde.active():
  timer=1.9 if night() else 3.1
  var a=h+Vector2.RIGHT.rotated(seq*2.4)*355
  if a.x<10 or a.y<10 or a.x>g.cfg.size-10 or a.y>g.cfg.size-10:a=h.move_toward(Vector2.ONE*g.cfg.size*.5,355)
  spawn(a)
 pet_cd-=dt
 var victim=g.nearest(g.mobs,h,150)
 var following=g.trail.active() and not victim
 var dest=victim.pos if victim else g.trail.lead() if following else h-Vector2(39*g.face,-11)
 pet=pet.move_toward(dest,dt*275)
 if following:pet=g.view.land.collide(pet,.2)
 if victim and pet_cd<=0 and pet.distance_to(victim.pos)<32:
  g.radio.progress(14)
  hit(victim,(6+4*s.tech[47+g.pack.model()%4]+3*s.tech[12]+(8 if g.bag.get("Амулет",0)>0 else 0)+int(g.pack.level())*3+g.pack.perk(1)+benefit(2))*(2 if g.pack.model()==1 else 1),true)
  pet_cd=.78-g.pack.perk(7)
 for e in g.mobs.duplicate():
  var d=e.pos.distance_to(h)
  e.cd-=dt
  if not watch(e,d,dt):
   e.wind=0.
   continue
  if z()==0:
   e.hp=min(e.max,e.hp+dt)
   if e.has("raid"):horde.s.hp[e.raid]=e.hp
  if e.get("wind",0)>0:
   e.wind-=dt
   if e.wind<=0:
    if d<52 and g.invul<=0:
     hurt(e.dmg,c.bosses[e.boss] if e.boss>=0 else c.mobs[e.kind][0])
     if e.kind==8:e.hp=min(e.max,e.hp+15)
    elif g.dash>0:
     g.dash_cd=0
     g.tell("Уклонение • рывок восстановлен")
    e.rest=.65
  elif d>29:
   e.slow=max(0,e.get("slow",0)-dt)
   g.view.land.chase(e,h,dt*(.42 if e.slow>0 else 1.0))
  else:
   e.rest=e.get("rest",0)-dt
   if e.rest<=0:e.wind=.42
  if d<225 and e.cd<0:
   e.cd=1.7 if e.hp<e.max*.5 and e.boss>=0 else 3.5
   ability(e)
 for o in zones.duplicate():
  o.t-=dt
  if o.t<0:
   if h.distance_to(o.p)<o.r:hurt(14)
   zones.erase(o)
func arrow(at,col):
 var a=g.hero.direction_to(at).rotated(g.view.heading)
 if at.distance_to(g.hero)<65:return
 var v=g.screen/2+a*107
 g.draw_line(v-a.rotated(.65)*18,v,col,6)
 g.draw_line(v-a.rotated(-.65)*18,v,col,6)
func attack():
 if g.kit.fight():return
 var ranged=safe_auto() and g.bag.get("Заряды",0)>0
 var e=g.focus.choose(240+s.tech[7]*30 if ranged else c.reach)
 if not e:return
 g.view.strike(e,ranged)
 g.tone(1)
 g.cooldown=c.cooldown/(1+s.tech[2]*.1)
 g.attack_period=g.cooldown
 g.face=1 if e.pos.x>=g.hero.x else -1
 g.life.s.energy=max(0,g.life.s.energy-2)
 beam=Vector2.ZERO
 if ranged:
  emit_noise(senses.ranged)
  beam=e.pos
  g.bag["Заряды"]-=1
 if not ranged:emit_noise(senses.melee)
 hit(e,g.focus.bonus()*(c.power+7*s.tech[0]+3*s.skills[1]+(12 if ranged else 0))*(2 if randf()<s.tech[11]*.05 else 1))
func safe_auto():return g.kit.s.gun<0
var sections=["Карта","База","Рюкзак","Крафт","Нефть","Технологии","Питомцы","Навыки","Задания","Рынок","Атлас","Пропуск"]
var pages=["map","base","bag","craft","oil","lab","pets","skills","tasks","trade","book","pass"]
var goods=["Заряды","Корм","Кислота","Ткань","Аптечка","Вода","Дерево","Электроника"]
func act(key):
 var p=key.split(":")
 var i=int(p[1])
 var n=g.bag
 match p[0]:
  "rank":return promote(i)
  "horde":
   horde.command(i)
   return
  "track":
   g.radio.track=i
   pass_tab=0
  "buy":g.radio.buy(i)
  "region":g.radio.map_tab=posmod(i,g.routes.cfg.regions.size())
  "map":
   if horde.active():
    g.go("horde")
    return g.tell("Заверши бой или отступи перед переходом")
   var area=int(c.zone[i])
   if not open(area):
    var prev=area-1
    var missing="Боссы и качалка"
    if prev in s.pumps:missing="Победи боссов"
    elif prev*2+1 in s.wins:missing="Запусти качалку"
    return g.tell(c.areas[prev]+" • "+missing)
   g.place=i
   g.farm()
   g.go("")
  "pets":
   var level=s.dogs[i]
   if level==0 or s.pet==i:
    if level>=10 or n.get("Корм",0)<level+2:return g.tell("Недостаточно корма или достигнут предел")
    n["Корм"]-=level+2
    s.dogs[i]+=1
   g.pack.s.active=-1
   s.pet=i
  "oil":
   if n.get("Нефть",0)<3:return g.tell("Иди по жёлтой стрелке к качалке")
   n["Нефть"]-=3
   g.add("Топливо",1)
  "lab":
   var l=s.tech[i]
   if l>=5:return
   if lv()<need(i,l):return g.tell("Нужен уровень %d"%need(i,l))
   if n.get("Детали",0)<(l+1)*6 or n.get("Топливо",0)<l:return g.tell("Не хватает деталей или топлива")
   n["Детали"]-=(l+1)*6
   g.add("Топливо",-l)
   s.tech[i]+=1
  "skills":
   if s.skills[i]>=10:return g.tell("Навык уже на максимуме")
   if lv()-1<=s.skills.reduce(func(a,b):return a+b):return g.tell("Новое очко за следующий уровень")
   s.skills[i]+=1
  "trade":
   if i==8 and n.get("Детали",0)>=2:
    n["Детали"]-=2
    g.add("Монеты",5)
   elif i<8 and n.get("Монеты",0)>=5:
    n["Монеты"]-=5
    g.add(goods[i],10 if i==0 else 2)
   else:g.tell("Недостаточно ресурсов")
  "tasks":
   if i==3 and s.quest<c.quests.size() and conditions()[s.quest]:
    g.tell("Награда  ·  15 монет и 35 опыта")
    s.quest+=1
    g.add("Монеты",15)
    g.life.s.xp+=35
   elif i<3 and s.daily[i]>=[10,5,1][i] and not i in s.orders:
    g.tell("Награда  ·  20 монет")
    s.orders.append(i)
    g.add("Монеты",20)
   elif i<3 and i in s.orders:g.tell("Награда уже получена")
   else:g.tell("Сначала выполни задание")
 g.store()
func conditions():
 return [0 in s.visited,g.kills>0,g.extra.blocks.size()>0,0 in s.pumps,0 in s.wins,1 in s.wins,2 in s.visited,1 in s.pumps,4 in s.visited,g.bag.get("Аптечка",0)>0,5 in s.visited,6 in s.visited,9 in s.wins]
func card(i,name,sub,k="",on=false):
 var w=(g.screen.x-80)/2
 var x=34+(i%2)*(w+10)
 var y=85+floor(i/2.0)*76
 var ui=g.ui
 ui.tile(x,y-9,w,71,ui.PANEL,ui.AMBER if on else ui.FAINT)
 var symbol={"skills":"skills","oil":"oil","tasks":"tasks","trade":"trade","vendor":"vendor"}.get(g.page,"star")
 if g.page=="tasks" and i<4:symbol=["map","attack","take","craft"][i]
 if g.page=="skills" and i<4:symbol=["vital","attack","craft","take"][i]
 if g.page=="trade" and i<8:symbol=ui.item_id(goods[i])
 ui.mark(symbol,Vector2(x+30,y+25),28,ui.AMBER if on else ui.accent())
 var font_size=17
 while font_size>12 and g.bold.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>w-83:font_size-=1
 g.text_b(Vector2(x+55,y+19),name,font_size,ui.FG)
 g.label(Vector2(x+55,y+45),sub,15,ui.MUTED)
 if k:
  ui.mark("next",Vector2(x+w-19,y+26),18,ui.MUTED)
  ui.hot(x,y-9,w,71,k)
func map_page():
 var ui=g.ui
 var w=g.screen.x
 var tab=g.radio.map_tab
 ui.heading("Карта",g.routes.cfg.regions[tab]+"   ·   %d / %d"%[tab+1,g.routes.cfg.regions.size()])
 ui.button(w-587,7,133,"Ориентиры","local",false,46)
 ui.mark("star",Vector2(w-426,32),24,ui.AMBER)
 g.label(Vector2(w-406,38),"Боссы  %d / %d"%[s.wins.size(),c.bosses.size()],16,ui.FG)
 ui.mark("oil",Vector2(w-255,32),24,ui.BLUE)
 g.label(Vector2(w-235,38),"Качалки  %d / %d"%[s.pumps.size(),c.areas.size()],16,ui.FG)
 var width=(w-74)/2
 for row in 8:
  var i=row+tab*8
  var area=int(c.zone[i])
  var here=i==g.place
  var locked=not open(area)
  var x=32+(row%2)*(width+10)
  var y=71+(row/2)*71
  var accent=ui.AMBER if here else ui.MUTED if locked else ui.MINT
  ui.tile(x,y,width,64,Color("38382e") if here else Color("14242b") if locked else ui.PANEL,ui.AMBER if here else ui.FAINT)
  var material=c.materials[i]
  var lair=i==int(c.lairs[area])
  ui.vista(16+i,Rect2(x+4,y+4,62,56),202,.54 if locked else 1.)
  if lair:
   var id=10+area
   var color=ui.MINT if id in s.wins else ui.AMBER if area*2+1 in s.wins else ui.MUTED
   ui.tile(x+13,y+12,42,40,ui.GLASS)
   ui.mark("check" if id in s.wins else "star",Vector2(x+34,y+32),26,color)
   ui.hot(x,y,68,64,"bossview:"+str(id))
  else:ui.mark(ui.item_id(material),Vector2(x+54,y+49),23,ui.MUTED if locked else ui.color(material))
  g.text_b(Vector2(x+74,y+25),c.places[i],16,ui.MUTED if locked else ui.FG)
  g.label(Vector2(x+74,y+49),c.areas[area]+"  •  "+material,14,ui.MUTED)
  g.rect(Vector2(x+width-130,y+12),Vector2(1,40),ui.FAINT)
  if g.trail.state.book.has(str(i)):
   var done=int(g.trail.state.book[str(i)][0])==3
   ui.mark("check" if done else "pets",Vector2(x+width-146,y+20),19,ui.MINT)
  var status="Вы здесь" if here else "Закрыто" if locked else "В путь  ›"
  g.label(Vector2(x+width-130,y+25),status,16,accent,130)
  var route=g.routes
  var progress="Пройдено" if route.done(i) else "★  %d / %d"%[route.count(i),route.total(i)]
  g.label(Vector2(x+width-130,y+49),progress,14,ui.AMBER if not locked else ui.MUTED,130)
  var inset=68 if lair else 0
  ui.hot(x+inset,y,width-inset,64,"cmap:"+str(i))
 ui.button(32,396,52,"‹","cregion:"+str(posmod(tab-1,g.routes.cfg.regions.size())),false,62)
 ui.button(89,396,124,"Маршруты","styles",true,62)
 ui.button(218,396,52,"›","cregion:"+str((tab+1)%g.routes.cfg.regions.size()),false,62)
 map_progress()
func map_progress():
 var ui=g.ui
 var area=0
 while area+1<c.areas.size() and open(area+1):area+=1
 var pumping=area in s.pumps
 var title=c.areas[area]
 if area+1<c.areas.size():title+="   →   "+c.areas[area+1]
 elif area*2+1 in s.wins and pumping:title+="   •   Сюжет пройден"
 else:title+="   •   Финальные цели"
 g.text_b(Vector2(32,380),title,17,ui.FG)
 if area+1<c.areas.size():
  g.label(Vector2(360,380),"Два босса и качалка откроют путь",15,ui.AMBER)
 var optional=0
 for j in 5:
  if 10+j in s.wins:optional+=1
 var chosen=z()
 if g.radio.map_tab==3:
  for j in 5:
   if not 10+j in s.wins:
    chosen=j
    break
 ui.button(g.screen.x-285,354,253,"Особые боссы   %d / 5   ›"%optional,"bossview:"+str(10+chosen),false,38)
 var width=(g.screen.x-328)/3.0
 for j in 2:
  var x=280+j*(width+8)
  var id=2*area+j
  var won=id in s.wins
  var goal=int(c.goal[j])
  var kills=mini(int(s.count[area]),goal)
  var ready=kills>=goal and (j==0 or id-1 in s.wins)
  var color=ui.MINT if won else Color("ff806e") if ready else ui.AMBER
  var note="Побеждён" if won else "Красная стрелка" if ready else "Побед  %d / %d"%[kills,goal]
  if not won and not ready and kills>=goal:note="После первого босса"
  ui.tile(x,396,width,62,ui.PANEL)
  ui.hot(x,396,width,62,"bossview:"+str(id))
  ui.mark("arrow",Vector2(x+width-16,437),16,color)
  ui.mark("check" if won else "star",Vector2(x+19,415),20,color)
  g.text_b(Vector2(x+35,421),c.bosses[id],16,ui.FG)
  g.label(Vector2(x+13,444),note,14,color)
  g.rect(Vector2(x+12,451),Vector2(width-24,3),ui.FAINT)
  g.rect(Vector2(x+12,451),Vector2((width-24)*(1.0 if won else float(kills)/goal),3),color)
 var pump_x=280+2*(width+8)
 var shade=ui.MINT if pumping else ui.AMBER
 ui.tile(pump_x,396,width,62,ui.PANEL)
 ui.mark("check" if pumping else "oil",Vector2(pump_x+19,415),20,shade)
 g.text_b(Vector2(pump_x+35,421),"Качалка",16,ui.FG)
 g.label(Vector2(pump_x+13,444),"Запущена" if pumping else "Жёлтая стрелка",14,shade)
func menu():
 if g.page=="mastery":return mastery()
 if g.page=="projects":
  projects_menu()
  return
 if g.page=="settings":
  g.ui.settings()
  return
 if g.page=="local":
  g.locator.draw()
  return
 if g.page=="horde":
  horde.draw()
  return
 var n=g.bag
 var page=g.page
 var title="Уровень %d  •  Опыт %d  •  Монеты %d"%[lv(),g.life.s.xp,n.get("Монеты",0)]
 if page=="pass":
  title="Уровень %d из 50    /    Очки %d"%[g.radio.level(),g.radio.score()]
  g.radio.season()
 if page=="vendor":
  title="Марта   /   Монеты %d   /   "%n.get("Монеты",0)+("Уедет через "+g.radio.eta() if g.radio.present() else "В пути")
  g.radio.store_page()
 if page=="radio":
  title="Эфир     /     "+g.radio.clock()
  g.radio.bulletin()
 if page=="map":
  map_page()
  return
 if page=="lab":
  g.ui.research()
  return
 if page=="skills":
  for i in 4:card(i,c.skills[i]+"   %d / 10"%s.skills[i],["+5 к здоровью","+3 к урону","−5% времени","+5 к радиусу сбора"][i],"cskills:"+str(i))
  var free=lv()-1-s.skills.reduce(func(a,b):return a+b)
  progress_panel("Свободные очки   %d"%free,"До уровня %d осталось %d опыта"%[lv()+1,120-int(g.life.s.xp)%120] if lv()<50 else "Максимальный уровень",float(int(g.life.s.xp)%120)/120 if lv()<50 else 1.,["tasks","lab"],["Задания","Технологии"])
 if page=="oil":
  card(0,"Перегнать 3 нефти → 1 топливо","Нефть  %d    /    Топливо  %d"%[n.get("Нефть",0),n.get("Топливо",0)],"coil:0",n.get("Нефть",0)>=3)
  card(1,"Качалки  %d / 5"%s.pumps.size(),"Каждые 25 с вылазки +%d нефти"%(s.pumps.size()*(1+s.tech[5])))
  for i in c.areas.size():
   var width=(g.screen.x-68.)/c.areas.size()
   var x=34+i*width
   var tint=g.ui.MINT if i in s.pumps else g.ui.MUTED
   g.ui.tile(x,170,width-6,92,g.ui.PANEL)
   g.ui.mark("check" if i in s.pumps else "oil",Vector2(x+width*.5-3,199),26,tint)
   g.label(Vector2(x,243),c.areas[i],15,tint,width-6)
  progress_panel("Сеть добычи","Подойди к качалке и нажми на ладонь" if s.pumps.size()<5 else "Все пять качалок работают",s.pumps.size()/5.,["map","base"],["Карта","Убежище"],278)
 if page=="tasks":
  daily_reset()
  var q=int(s.quest)
  var ready=q<13 and conditions()[q]
  card(0,c.quests[q] if q<13 else "История завершена","Забрать 15 монет и 35 опыта" if ready else "Путь   %d / 13"%q,"ctasks:3" if q<13 else "",ready)
  for i in 3:
   var need_count=[10,5,1][i]
   var done=i in s.orders
   var claimable=not done and s.daily[i]>=need_count
   var detail="Забрать 20 монет" if claimable else "Сегодня   %d / %d    ·    20 монет"%[s.daily[i],need_count]
   card(i+1,["Победи 10 врагов","Собери 5 ресурсов","Создай предмет"][i],"Получено" if done else detail,"" if done else "ctasks:"+str(i),claimable)
  progress_panel("Путь   %d / 13"%q,"Задания на сегодня   %d / 3"%s.orders.size(),q/13.,["map","craft"],["Карта","Мастерская"])
  g.ui.button(g.screen.x-580,265,213,"Последний рейс","plot:open",false,52)
  var count=0
  for row in projects:
   if not row[0] in s.projects and project_value(row[0])>=row[4]:count+=1
  g.ui.button(g.screen.x-355,265,298,"Инженерные задания"+("   +%d"%count if count else "   ›"),"projects",count>0,52)
 if page=="trade":
  g.btn(352,402,330,"Марта • "+("на базе " if g.radio.present() else "через ")+g.radio.eta(),"vendor",g.radio.present())
  for i in 8:card(i,goods[i]+(" × 10" if i==0 else " × 2"),("Механик" if i<4 else "Знахарь")+" • 5 монет","ctrade:"+str(i))
  g.btn(34,402,300,"Обмен • 2 детали → 5 монет","ctrade:8",true)
 var caption={"tasks":"Задания","skills":"Навыки","oil":"Нефтедобыча","trade":"Рынок","pass":"Пропуск","vendor":"Торговец","radio":"Эфир"}.get(page,"")
 g.ui.heading(caption,g.radio.clock() if page=="radio" else title)
 if page in ["skills","tasks"]:
  var ranks=available_ranks()
  g.ui.button(g.screen.x-309,7,211,"Мастерство"+("   +%d"%ranks if ranks else ""),"mastery",ranks>0,46)
func progress_panel(name,note,fraction,actions,labels,y=250):
 var ui=g.ui
 var w=g.screen.x-68
 ui.tile(34,y,w,104,ui.GLASS,ui.FAINT)
 g.text_b(Vector2(54,y+36),name,19,ui.FG)
 g.label(Vector2(54,y+66),note,16,ui.MUTED)
 ui.meter(54,y+82,w-40,6,fraction,ui.accent())
 for i in 2:ui.button(34+i*(w+12)*.5,398,(w-12)*.5,labels[i],actions[i],i==0,55)
var pass_tab=0
func rewards():g.radio.claim()
func coach():
 horde.hud()
 if g.trail.hud():return
 if g.story.hud():return
 if horde.active():return
 if s.step>=c.tutorial.size() or danger_time()<INF or g.extra.get("guard",0)>0:return
 var i=int(s.step)
 g.ui.tile(g.screen.x/2-155,77,267,46,g.PANEL,g.ui.AMBER)
 g.label(Vector2(g.screen.x/2-155,105),c.tutorial[i],14,g.GOLD,267)
 if [g.axis.length()>0,g.bag.get("Дерево",0)>0,g.bag.get("Камень",0)>0,g.bag.get("Топор",0)>0,g.kills>0,g.extra.blocks.values().any(func(b):return b.name=="Костёр"),g.kills>=12][i]:s.step+=1
func scope(at):
 return ((at-g.hero).rotated(g.view.heading)*.103).limit_length(48)
func radar():
 var p=Vector2(g.screen.x-96,135)
 var grid=Color("8ac5cb48")
 g.draw_circle(p,60,Color("081a20cb"),true,-1,true)
 for i in [31,53]:g.draw_arc(p,i,0,TAU,60,grid,1,true)
 g.draw_arc(p,59,0,TAU,72,Color("b0dadc99"),1.5,true)
 for j in 4:
  var axis=Vector2.UP.rotated(j*PI/2)
  g.draw_line(p+axis*9,p+axis*53,grid,1,true)
  g.draw_line(p+axis*54,p+axis*59,g.ui.MUTED,2,true)
 var north=Vector2.UP.rotated(g.view.heading)
 g.draw_circle(p+north*55,3,g.ui.MINT,true,-1,true)
 for e in g.mobs:
  if e.pos.distance_to(g.hero)>510 and e.boss<0 and not e.has("raid"):continue
  var tint=g.ui.RED if e.mode=="hunt" else g.GOLD if e.mode=="listen" else g.ui.MUTED
  if e.has("raid"):tint=g.ui.MINT
  var pos=p+scope(e.pos)
  g.draw_circle(pos,4 if e.boss>=0 else 2.4,tint,true,-1,true)
  if e.mode=="hunt":g.draw_arc(pos,4.8+.7*sin(g.clock*5),0,TAU,16,Color(tint,.58),1,true)
 if g.trail.active():g.ui.mark("pets",p+scope(g.trail.spot),24,g.ui.AMBER)
 if g.story.have_marker():g.ui.mark("star",p+scope(g.story.spot),20,g.ui.MINT)
 if g.pack.available():g.ui.mark("pets",p+scope(g.pack.spot),18,g.ui.MINT)
 if not z() in s.pumps:g.ui.mark("oil",p+scope(rig),14,g.GOLD)
 if event_pos!=Vector2.ZERO:g.ui.mark("radio",p+scope(event_pos),15,Color.CYAN)
 if g.radio.has_cache() and g.bag.get("Компас",0)>0:g.ui.mark("box",p+scope(g.radio.cache_pos),15,Color.VIOLET)
 if target()!=null:g.ui.mark("book",p+scope(target()),17,g.ui.RED)
 g.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-7),p+Vector2(5,6),p+Vector2(0,3),p+Vector2(-5,6)]),g.WHITE)
func daily_reset():
 if g.radio.day()!=s.day:
  s.day=g.radio.day()
  s.orders=[]
  s.daily=[0,0,0]

func death():
 if g.extra.has("defeat"):return
 var lost={}
 for key in ["Детали","Дерево","Камень","Металлолом","Ткань","Железо"]:
  var n=floor(g.bag.get(key,0)*c.recovery.loss)
  if n>=1:
   lost[key]=n
   g.bag[key]-=n
 if lost.size():
  s.grave={"place":g.place,"x":g.hero.x,"y":g.hero.y,"items":lost,"until":Time.get_unix_time_from_system()+c.recovery.seconds}
 g.extra.defeat={"reason":g.fatal_cause if g.fatal_cause else "Заражённые","place":g.place,"lost":lost}
 if horde.active():horde.finish(false)

func danger_time():
 var first=INF
 for zone in zones:
  if g.hero.distance_squared_to(zone.p)<zone.r*zone.r:first=minf(first,zone.t)
 return first

# Search only once per stationary dodge, with the previous backwards dodge as tie breaker.
func evade(back):
 if danger_time()==INF:return back
 var best=back
 var score=-INF
 for i in 16:
  var dir=back.rotated(i*TAU/16)
  var p=g.hero
  for step in 5:
   var to=(p+dir*15).clamp(Vector2.ONE*15,Vector2.ONE*(c.size-15))
   p=g.view.land.collide(to)
  var margin=999.
  var penalty=0.
  for zone in zones:
   var d=p.distance_to(zone.p)-zone.r
   margin=minf(margin,d)
   if d<0:penalty+=200./(.5+zone.t)
  var value=margin-penalty+.05*p.distance_to(g.hero)
  if value>score:
   best=dir
   score=value
 return best

var projects=JSON.parse_string(FileAccess.get_file_as_string("res://projects.json"))
func project_value(key):
 var life=g.life
 match key:
  "bench":return int(life.built(g,"Верстак"))
  "supply":return int(life.built(g,"Колодец"))+int(life.built(g,"Огород"))
  "power":return int(life.powered(g))
  "lab":return s.tech.filter(func(rank):return rank>0).size()
  "pump":return s.pumps.size()
  "kennel":return int(life.built(g,"Вольер"))+int(not g.pack.s.list.is_empty())
  "cold":return int(life.built(g,"Холодильник"))+int(life.powered(g))
  "fort":return g.fort.s.level
 return 0
func project_claim(i):
 if g.page!="projects" or i<0 or i>=projects.size():return
 var row=projects[i]
 if row[0] in s.projects or project_value(row[0])<row[4]:return
 s.projects.append(row[0])
 g.add(row[5],int(row[6]))
 g.kit.stash_extra()
 g.store()
 g.tell("Получено   ·   %s × %d"%[row[5],row[6]])
func projects_menu():
 var ui=g.ui
 ui.heading("Инженерные задания","Выполнено   %d / %d"%[s.projects.size(),projects.size()])
 var w=(g.screen.x-76)/2.
 var step=(g.screen.y-148)/4.
 for i in projects.size():
  var row=projects[i]
  var paid=row[0] in s.projects
  var current=int(row[4]) if paid else mini(project_value(row[0]),row[4])
  var ready=current>=row[4] and not paid
  var x=32+(i%2)*(w+12)
  var y=73+(i/2)*step
  var tint=ui.MINT if paid else ui.AMBER if ready else ui.MUTED
  ui.tile(x,y,w,step-7,ui.GLASS if paid else ui.PANEL,tint if ready else ui.FAINT)
  ui.mark("check" if paid else row[3],Vector2(x+28,y+30),31,ui.FG)
  g.text_b(Vector2(x+53,y+27),row[1],17,ui.FG)
  g.label(Vector2(x+53,y+50),row[2],14,ui.MUTED)
  ui.meter(x+53,y+59,w-191,4,current/float(row[4]),ui.MINT)
  ui.item(row[5],Vector2(x+w-93,y+23),24)
  g.label(Vector2(x+w-75,y+29),"× %d"%row[6],15,tint)
  g.label(Vector2(x+w-127,y+56),"Получено" if paid else "Забрать" if ready else "%d / %d   ›"%[current,row[4]],15,tint,118)
  if not paid:ui.hot(x,y,w,step-7,"project:"+str(i) if ready else row[7])
 ui.button(32,g.screen.y-70,224,"К заданиям","tasks",false,50)
 g.label(Vector2(280,g.screen.y-39),"Коснись задания, чтобы открыть нужный раздел или забрать награду.",15,ui.MUTED)

# Each rank is earned through play and applied once, on explicit claim.
const PRACTICE=[
 ["Следопыт","wood","Серии из 5 сборов",[1,6,20],"+%d опыта за серию",3],
 ["Акробат","dash","Точные рывки",[1,5,16],"+%d энергии за точный рывок",2],
 ["Кинолог","pets","Победы питомца",[3,15,45],"+%d к урону питомца",2],
 ["Мастер","craft","Заказы выполнены",[3,12,40],"−%d%% времени изготовления",4],
 ["Фермер","Ягоды","Собрано грядок",[2,10,30],"+%d ягод с грядки",1],
 ["Связист","radio","События завершены",[1,5,15],"+%d монет за событие",5]
]
func practice(i):s.practice[i]=mini(int(s.practice[i])+1,PRACTICE[i][3][-1])
func grade(i):return int(s.grades[i])
func benefit(i):return grade(i)*PRACTICE[i][5]
func earned(i):return grade(i)<3 and s.practice[i]>=PRACTICE[i][3][grade(i)]
func available_ranks():
 var count=0
 for i in 6:count+=int(earned(i))
 return count
func promote(i):
 if g.page!="mastery" or i<0 or i>=6 or not earned(i):return
 s.grades[i]=grade(i)+1
 g.store()
 g.tone(3)
func mastery():
 var ui=g.ui
 var w=g.screen.x
 ui.heading("Мастерство","Ранги   %d / 18"%s.grades.reduce(func(a,b):return a+b))
 ui.button(w-286,7,184,"К навыкам","skills",false,46)
 var width=(w-84.)/3
 for i in 6:
  var row=PRACTICE[i]
  var x=30+(i%3)*(width+12)
  var y=77+(i/3)*191
  var rank=grade(i)
  var ready=earned(i)
  var goal=row[3][mini(rank,2)]
  var tint=ui.AMBER if ready else ui.MINT
  ui.tile(x,y,width,178,ui.PANEL,tint if ready else ui.RIM)
  ui.mark(row[1],Vector2(x+31,y+30),31,ui.FG)
  g.text_b(Vector2(x+58,y+37),row[0],19,ui.FG)
  for j in 3:
   var pos=Vector2(x+width-59+j*16,y+29)
   g.draw_colored_polygon(PackedVector2Array([pos+Vector2(0,-7),pos+Vector2(6,0),pos+Vector2(0,7),pos+Vector2(-6,0)]),ui.MINT if j<rank else ui.AMBER if ready and j==rank else ui.RIM)
  g.label(Vector2(x+15,y+68),row[2],15,ui.MUTED)
  g.label(Vector2(x+width-84,y+68),"%d / %d"%[mini(s.practice[i],goal),goal],15,tint,78)
  ui.meter(x+16,y+80,width-32,5,float(s.practice[i])/goal,tint)
  g.label(Vector2(x+14,y+111),row[4]%(mini(rank+1,3)*row[5]),15,ui.FG)
  if ready:ui.button(x+13,y+122,width-26,"Получить ранг "+str(rank+1),"crank:"+str(i),true,46)
  else:g.label(Vector2(x,y+151),"Высший ранг" if rank==3 else "Следующий ранг   ·   %d"%(rank+1),16,ui.MINT if rank==3 else ui.MUTED,width)
