extends RefCounted
var cost=JSON.parse_string(FileAccess.get_file_as_string("res://base.json"))
var chosen=0
var angle=0
var hover=-1
var selection=-1
const cols=20
var start=Vector2(36,82)
var pointer=-1
var wing=false
var choosing=false
var bag_page=0
func point(i):
 return Vector2(i%20-9.5,floor(i/20.0)-4.5-(15 if i>=200 else 0))*1.52
func index(i):
 return (i+200)%300 if wing else i
func grid(at):
 if choosing:return -1
 var v=((at-start)/32).floor()
 return index(int(v.x+cols*v.y)) if v.x>=0 and v.x<cols and v.y>=0 and v.y<10 else -1
func find(g,i):
 return g.extra.blocks.get(str(i))
func put(g,i):
 if i<0 or i>=300:return
 if template>=0:return place_group(g,i)
 if moving>=0:
  if find(g,i):return g.tell("Клетка занята")
  var block=find(g,moving)
  if not block:return reset_tools()
  g.extra.blocks[str(i)]=block
  g.extra.blocks.erase(str(moving))
  if g.extra.get("bed",-1)==moving:g.extra.bed=i
  selection=i
  reset_tools()
  g.store()
  return
 var tile=find(g,i)
 if tile:
  selection=i
  return
 var key=cost.keys()[chosen]
 if g.bag["Дерево"]<cost[key]:
  g.tell("Нужно дерево • "+str(int(cost[key])))
  return
 g.bag["Дерево"]-=cost[key]
 g.extra.blocks[str(i)]={"name":key,"rot":angle,"hp":100,"stock":{},"time":0,"tier":1}
 selection=i
 g.store()
func transfer(g,key,send):
 var tile=find(g,selection)
 if not tile:return
 var a=g.bag if send else tile.stock
 var b=tile.stock if send else g.bag
 if send and tile.stock.size()>=20 and not key in tile.stock:return g.tell("Сундук заполнен")
 var n=min(a.get(key,0),99-b.get(key,0))
 if n<1:return g.tell("Нет места в стопке")
 a[key]-=n
 b[key]=b.get(key,0)+n
 if a[key]==0 and not send:a.erase(key)
 g.store()
func refuel(g):
 if not g.life.built(g,"Генератор"):return g.tell("Построй или почини генератор")
 if g.bag.get("Топливо",0)<1:return g.tell("Нужно топливо")
 g.bag["Топливо"]-=1
 g.life.s.power_end=maxf(g.life.s.power_end,Time.get_unix_time_from_system())+g.life.config.fuel_seconds
 g.tell("Генератор работает • новые заказы быстрее")
 g.store()
func garden(g,t,now):
 var cfg=g.life.config
 if t.time==0:
  if g.bag.get("Семена",0)<1:return g.tell("Семена можно сделать на верстаке")
  g.bag["Семена"]-=1
  t.time=now+cfg.seed_time
  t.watered=false
  g.tell("Посеяно • полив ускорит рост")
 elif t.time<=now:
  g.run.practice(4)
  g.add("Ягоды",int(cfg.harvest)+g.run.benefit(4))
  g.add("Семена",1)
  t.time=0
  g.tell("Ягоды +%d   •   Семена +1"%(cfg.harvest+g.run.benefit(4)))
 elif t.get("watered",false):g.tell("До урожая %d с"%ceil(t.time-now))
 elif g.bag.get("Вода",0)<1:g.tell("Для полива нужна вода")
 else:
  g.bag["Вода"]-=1
  t.time=maxf(now,t.time-cfg.water_time)
  t.watered=true
  g.tell("Полито • до урожая %d с"%ceil(t.time-now))
func caption(t,now):
 if t.hp<=0:return "Разрушено"
 var left=ceili(t.time-now)
 match t.name:
  "Огород":
   if t.time==0:return "Посеять • 1 семя"
   if left<=0:return "Собрать урожай"
   return ("Рост • %d с" if t.get("watered",false) else "Полить • %d с")%left
  "Колодец","Холодильник":
   if left>0:return "Ещё %d с"%left
   return "Набрать воду" if t.name=="Колодец" else "Охладить воду"
  "Кровать":return "Отдых и привязка"
  "Генератор":return "Мастерская"
 return "Использовать"
func act(g,k):
 if k.begins_with("tend:"):return tend(g,int(k.substr(5)))
 if k=="farmplan" and g.page=="garden":
  g.go("estate")
  return act(g,"plan:2")
 if k=="restock" and g.page=="chest":
  var box=find(g,selection)
  if not box or box.hp<=0 or box.name!="Сундук":return
  var moved=0
  for key in box.stock.keys():
   if g.kit.family(key)!=4 or key=="Монеты" or key in g.kit.s.belt:continue
   var n=mini(99-int(box.stock[key]),int(g.bag.get(key,0)))
   if n<=0:continue
   g.add(key,-n)
   box.stock[key]+=n
   moved+=n
  if moved:g.store()
  return g.tell("В сундук   +%d"%moved if moved else "Нет подходящих материалов")
 if k=="plans" and g.page=="estate":
  plan_page=1-plan_page
  return
 if k=="turn" and template>=0:
  turned=not turned
  if not fits(g,footprint(template,anchor)):anchor=-1
  return
 if k=="repairall" and g.page=="estate":return repair_all(g)
 if k.begins_with("plan:") and g.page=="estate":
  var idx=int(k.substr(5))
  if idx<0 or idx>=layouts.size():return
  g.go("base")
  selection=-1
  template=idx
  return
 if k=="confirm" and template>=0 and anchor>=0:return place_group(g,anchor,true)
 if k=="cancel":
  reset_tools()
  return
 if k=="move" and find(g,selection):
  moving=selection
  return
 var now=Time.get_unix_time_from_system()
 if k.begins_with("pick:"):
  chosen=int(k.substr(5))
  selection=-1
  choosing=false
  return
 var tile=find(g,selection)
 match k:
  "bagpage":bag_page+=1
  "fuel":return refuel(g)
  "wing":
   anchor=-1
   wing=not wing
   selection=-1
   hover=-1
  "catalog":
   choosing=not choosing
   hover=-1
  "fix":
   if not tile:return
   if tile.hp<tile.tier*100:
    if g.bag["Дерево"]<2:return g.tell("Для ремонта нужно 2 дерева")
    g.bag["Дерево"]-=2
    tile.hp=tile.tier*100
   elif tile.tier<4:
    var need=["Камень","Металлолом","Железо"][int(tile.tier)-1]
    if g.bag.get(need,0)<3:
     g.tell("Нужно ×3 • "+need)
     return
    g.bag[need]-=3
    tile.tier+=1
    tile.hp=tile.tier*100
  "prev","next":
   selection=-1
   chosen=posmod(chosen+(1 if k=="next" else -1),cost.size())
  "rotate":
   if tile:tile.rot=1-int(tile.rot)
   else:angle=1-angle
  "remove":
   if not tile:return
   if tile.stock.size():return g.tell("Сначала освободи сундук")
   if tile.name=="Огород" and tile.time>0:return g.tell("Сначала собери урожай")
   var id=g.life.config.stations.find(tile.name)
   if id>=0 and g.life.jobs(id).size():return g.tell("Дождись завершения заказов")
   if selection==g.extra.get("bed",-1):g.extra.erase("bed")
   g.add("Дерево",floor(cost[tile.name]/2))
   g.extra.blocks.erase(str(selection))
   selection=-1
  "use":
   if tile and tile.hp<=0:return
   if not tile:return
   if tile.name in g.life.config.stations:
    g.go("craft")
    g.life.show_station(g,g.life.config.stations.find(tile.name))
    return
   match tile.name:
    "Вольер":
     g.go("pets")
     g.pack.command("den")
    "Кровать":
     g.hp=g.max_health()
     g.life.s.energy=100
     g.extra.bed=selection
     g.tell("Силы восстановлены • точка возрождения здесь")
    "Сундук":
     bag_page=0
     g.go("chest")
    "Огород":garden(g,tile,now)
    "Колодец","Холодильник":
     if tile.time>now:return g.tell("Ещё %d с"%ceil(tile.time-now))
     if tile.name=="Колодец":
      g.add("Вода",3)
      tile.time=now+120
      g.tell("Вода +3")
     else:
      if not g.life.powered(g):return g.tell("Заправь генератор")
      if g.bag.get("Вода",0)<1:return g.tell("Нужна вода из колодца")
      g.bag["Вода"]-=1
      g.add("Хладогель",1)
      tile.time=now+g.life.config.fridge_time
      g.tell("Хладогель +1 • защита от жары")
    "Лампа":g.tell("Освещение включено" if g.life.powered(g) else "Заправь генератор")
  _:
   if k.begins_with("in:"):transfer(g,k.substr(3),true)
   if k.begins_with("out:"):transfer(g,k.substr(4),false)
 g.store()
func draw(g):
 var w=g.screen.x
 if g.page=="chest":
  var stock=find(g,selection).stock
  g.btn(w-245,8,150,"Доложить","b:restock",false,46)
  for side in 2:
   var source=g.bag if side==0 else stock
   var ui=g.ui
   var width=(w-78.)*.5
   var x=30+side*(width+18)
   var tint=ui.MINT if side==0 else ui.AMBER
   ui.mark("bag" if side==0 else "box",Vector2(x+15,32),29,tint)
   g.text_b(Vector2(x+40,40),"Рюкзак" if side==0 else "Сундук   %d / 20"%stock.size(),21,g.WHITE)
   g.label(Vector2(x,93),"Коснись, чтобы положить" if side==0 else "Коснись, чтобы забрать",15,tint)
   ui.tile(x,106,width,352,ui.GLASS)
   if not source.values().any(func(v):return v>0):
    ui.mark("bag" if side==0 else "box",Vector2(x+width/2,250),44,ui.MUTED)
    g.label(Vector2(x,309),"Пока пусто",16,ui.MUTED,width)
   var i=0
   if side==0:
    var count=0
    for k in source:
     if source[k]>0:count+=1
    var pages=maxi(1,ceili(count/21.0))
    bag_page%=pages
    if pages>1:g.btn(243,8,172,"Ещё  %d / %d"%[bag_page+1,pages],"b:bagpage",false,46)
    i=-21*bag_page
   for key in source:
    if source[key]<=0:continue
    if i<0:
     i+=1
     continue
    if i>=21:break
    var span=(width-10)/3.
    var px=x+7+(i%3)*span
    var py=112+floor(i/3.)*49
    ui.tile(px,py,span-4,45,ui.PANEL)
    ui.mark(ui.item_id(key),Vector2(px+17,py+22),24,ui.color(key))
    var n=14
    while n>10 and ThemeDB.fallback_font.get_string_size(key,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>span-41:n-=1
    g.label(Vector2(px+33,py+19),key,n,g.WHITE)
    g.label(Vector2(px+33,py+37),"× %d"%source[key],13,tint)
    ui.hot(px,py,span-4,45,"b:"+("in:" if side==0 else "out:")+key)
    i+=1
  return
 var now=Time.get_unix_time_from_system()
 var powered=g.life.powered(g)
 var left=maxi(0,ceili(g.life.s.power_end-now))
 g.ui.mark("base",Vector2(47,31),28,g.ui.AMBER)
 g.text_b(Vector2(70,39),"Убежище",19,g.WHITE)
 g.ui.mark(g.ui.item_id("Дерево"),Vector2(185,32),21,g.ui.AMBER)
 g.label(Vector2(201,38),"%d"%g.bag["Дерево"],15,g.GOLD)
 g.ui.tile(692,74,242,347,g.ui.GLASS)
 if not choosing:g.ui.tile(30,76,651,331,g.ui.GLASS,g.ui.FAINT)
 g.btn(316,8,257,("Питание %02d:%02d   +15 мин"%[left/60,left%60]) if powered else "Заправить • 1 топливо","b:fuel",powered,44)
 g.btn(585,8,131,"На юг  ↓" if wing else "На север  ↑","b:wing",false,44)
 g.btn(726,8,126,"Штаб","estate",true,44)
 var x=701
 var tile=find(g,selection)
 if template<0 and moving<0:g.btn(x+69,83,87,"Назад" if choosing else "Все","b:catalog",choosing)
 if choosing:
  for j in cost.size():
   var item=cost.keys()[j]
   var x0=36+j%4*160
   var y0=82+j/4*64
   g.ui.surface(x0,y0,154,57,chosen==j,g.ui.GLASS)
   var ink=g.INK if chosen==j else g.WHITE
   icon(g,item,Vector2(x0+8,y0+18),ink)
   g.label(Vector2(x0+34,y0+23),item,13,ink)
   g.label(Vector2(x0+34,y0+44),"%d дер."%cost[item],14,g.INK if chosen==j else g.GOLD)
   g.ui.hot(x0,y0,154,57,"b:pick:"+str(j))
  return
 var draft=footprint(template,anchor) if template>=0 else {}
 for j in 200:
  var i=index(j)
  var p=start+Vector2(j%20,floor(j/20.0))*32
  var b=find(g,i)
  g.rect(p,Vector2(31,31),Color("40526d") if b else (Color("20374c") if i>=200 else Color("203a3c")))
  if j%5==0:g.rect(p,Vector2(1,32),Color("76989e80"))
  if (j/20)%5==0:g.rect(p,Vector2(32,1),Color("76989e80"))
  if b:
   g.rect(p+Vector2(3,3),Vector2(25,3) if b.rot==0 else Vector2(3,25),g.GOLD if b.hp>0 else Color.RED)
   icon(g,b.name,p+Vector2(6,8),g.WHITE if b.hp>0 else Color("fa614d"))
  if draft.has(str(i)):
   g.rect(p,Vector2(31,31),Color("1e685d"))
   icon(g,draft[str(i)],p+Vector2(6,8),g.ui.MINT)
  if b and b.hp<b.tier*100:g.draw_circle(p+Vector2(25,25),4,g.ui.RED)
  if selection==i or hover==i:g.draw_rect(Rect2(p,Vector2(31,31)),Color.RED if hover==i and (b or g.bag["Дерево"]<cost[cost.keys()[chosen]]) else g.ui.MINT,false,2)
 if template>=0 or moving>=0:
  var placing=template>=0
  var label=layouts[template][0] if placing else "Перенос"
  g.text_b(Vector2(x+10,123),label,20,g.WHITE)
  g.label(Vector2(x,165),"Дерево   × %d"%price(template) if placing else find(g,moving).name,17,g.GOLD,225)
  g.label(Vector2(x,217),"Выбери пустую клетку" if anchor<0 else "Проверь размещение",16,g.WHITE,225)
  if anchor>=0:g.btn(x,240,225,"Построить","b:confirm",true)
  if placing:g.btn(x,304,225,"Повернуть","b:turn",turned,48)
  g.btn(x,361,225,"Отмена","b:cancel",false,48)
  return
 var key=cost.keys()[chosen]
 g.btn(x,83,64,"<","b:prev")
 g.btn(x+161,83,64,">","b:next")
 g.label(Vector2(x,168),("%s • %d HP" % [tile.name,tile.hp]) if tile else ("%s • %d дер." % [key,cost[key]]),18,g.GOLD,225)
 g.btn(x,181,225,"Повернуть","b:rotate")
 if not tile:
  g.btn(x,250,225,"Готовые планы","estate")
  g.label(Vector2(x,326),"Выбери клетку на плане",15,g.WHITE,225)
  g.label(Vector2(x,354),"Построено   %d / 300"%g.extra.blocks.size(),15,g.ui.MUTED,225)
  g.ui.meter(x+17,377,191,5,g.extra.blocks.size()/300.,g.ui.AMBER)
 if tile:
  g.btn(x,243,225,caption(tile,now),"b:use",true)
  g.btn(x,305,116,"Перенос","b:move")
  g.btn(x+122,305,103,"Снести","b:remove")
  g.btn(x,366,225,("Ремонт • 2 дерева" if tile.hp<tile.tier*100 else ("Улучшить • ур. %d"%(tile.tier+1) if tile.tier<4 else "Макс. уровень")),"b:fix")
 g.btn(36,412,162,"Верстак","craft")
 g.btn(207,412,155,"Рюкзак","bag")
 g.btn(371,412,305,"Войти в убежище • 3D","shelter",true)
 g.btn(697,427,223,"Оборона","shield",false,45)
const plans={
 "Стена":[[1,3,19,3,19,17,1,17,1,3],[1,10,19,10],[7,3,7,10],[13,10,13,17]],
 "Дверь":[[3,19,3,1,17,1,17,19],[4,2,13,5,13,19,4,17],[9,11,10,11]],
 "Костёр":[[10,15,4,12,4,7,7,9,10,1,15,7,16,12,10,15],[2,19,18,15],[18,19,2,15]],
 "Кровать":[[1,5,1,18],[1,14,19,14,19,18],[1,8,7,8,7,14],[7,10,18,10,19,14]],
 "Огород":[[2,18,18,18],[10,18,10,10,3,8,1,3,7,4,10,10,14,5,19,4,17,10,10,12]],
 "Пол":[[1,10,10,3,19,10,10,17,1,10],[6,7,15,13],[6,13,15,7]],
 "Окно":[[2,2,18,2,18,18,2,18,2,2],[10,2,10,18],[2,10,18,10]],
 "Ворота":[[1,19,1,4,19,4,19,19],[4,6,4,17,16,17,16,6],[10,5,10,17]],
 "Ловушка":[[1,16,4,5,7,16,10,5,13,16,16,5,19,16,1,16]],
 "Печь":[[2,18,2,9,7,6,7,1,13,1,13,6,18,9,18,18,2,18],[7,17,7,12,10,10,13,12,13,17]],
 "Лампа":[[7,14,3,9,3,5,7,1,13,1,17,5,17,9,13,14,7,14],[8,18,12,18]],
 "Холодильник":[[4,1,16,1,16,19,4,19,4,1],[4,8,16,8],[7,11,7,14]]
}
const symbols={"Вольер":"pets","Сундук":"box","Колодец":"water","Верстак":"craft","Турель":"shield","Химстанция":"lab","Оружейный стол":"armory","Генератор":"bolt"}
func icon(g,item,p,color):
 if item in symbols:
  g.ui.mark(symbols[item],p+Vector2(10,10),23,color)
  return
 for line in plans.get(item,[]):
  var pts=PackedVector2Array()
  for j in range(0,line.size(),2):pts.append(p+Vector2(line[j],line[j+1]))
  g.draw_polyline(pts,color,1.8,true)

var layouts=JSON.parse_string(FileAccess.get_file_as_string("res://layouts.json"))
var plan_page=0
var turned=false
var template=-1
var anchor=-1
var moving=-1
var repair_confirm=false
func reset_tools():
 turned=false
 template=-1
 anchor=-1
 moving=-1
 repair_confirm=false
func price(id):
 var total=0
 for part in layouts[id][3]:total+=int(cost[part[2]])
 return total
func footprint(id,cell):
 var result={}
 if cell<0 or cell>=300:return result
 var row=cell/20
 for part in layouts[id][3]:
  var x=cell%20+int(part[1 if turned else 0])
  var y=row+int(part[0 if turned else 1])
  if x>=20 or y>=15 or (row<10 and y>=10):return {}
  result[str(y*20+x)]=part[2]
 return result
func fits(g,cells):
 if cells.is_empty():return false
 for id in cells:
  if g.extra.blocks.has(id):return false
 return true
func place_group(g,cell,confirmed=false):
 var cells=footprint(template,cell)
 if not fits(g,cells):
  anchor=-1
  return g.tell("Выбери свободную площадку внутри сектора")
 if not confirmed:
  anchor=cell
  return
 var bill=price(template)
 if g.bag.get("Дерево",0)<bill:return g.tell("Нужно дерева   × %d"%bill)
 for id in cells:g.extra.blocks[id]={"name":cells[id],"rot":int(turned),"hp":100,"stock":{},"time":0,"tier":1}
 g.add("Дерево",-bill)
 reset_tools()
 selection=cell
 g.store()
 g.tell("Готово   ·   Построек %d"%cells.size())
func damaged(g):
 return g.extra.blocks.values().filter(func(b):return b.hp<b.tier*100)
func repair_all(g):
 var broken=damaged(g)
 var bill=broken.size()*2
 if bill==0:return g.tell("Все постройки целы")
 if g.bag.get("Дерево",0)<bill:return g.tell("Нужно дерева   × %d"%bill)
 if not repair_confirm:
  repair_confirm=true
  return
 g.add("Дерево",-bill)
 for b in broken:b.hp=b.tier*100
 repair_confirm=false
 g.store()
 g.tell("Отремонтировано   ·   %d"%broken.size())
func estate(g):
 var ui=g.ui
 var w=g.screen.x
 var left=round(w*.42)
 var fort=g.fort
 var broken=damaged(g).size()
 var level=fort.s.level
 var live=g.life.powered(g)
 var stock=0
 for b in g.extra.blocks.values():
  for n in b.stock.values():stock+=int(n)
 ui.heading("Штаб",fort.stages[level]+"    /    Постройки  %d из 300"%g.extra.blocks.size())
 ui.button(w-412,7,148,"По следу","trail:open",g.trail.active(),46)
 ui.item("Дерево",Vector2(w-231,32),26)
 g.label(Vector2(w-207,39),str(int(g.bag.get("Дерево",0))),18,ui.AMBER)
 ui.tile(30,75,left-44,308,ui.GLASS)
 g.text_b(Vector2(50,110),"Состояние базы",21,ui.FG)
 var details=["Защита","Питание","В сундуках","Повреждено"]
 var values=["%d / %d"%[fort.strength(),fort.power()],g.radio.fmt(g.life.s.power_end-Time.get_unix_time_from_system()) if live else "Отключено","%d шт."%stock,"%d"%broken]
 for i in 4:
  var y=143+i*41
  ui.mark(["shield","bolt","box","craft"][i],Vector2(61,y),24,ui.FG)
  g.label(Vector2(85,y+6),details[i],16,ui.MUTED)
  g.label(Vector2(left-159,y+6),values[i],16,ui.AMBER if i==3 and broken else ui.FG,142)
 ui.button(44,308,left-72,("Подтвердить" if repair_confirm else "Починить всё")+"   ·   %d дер."%(broken*2) if broken else "Все постройки целы","b:repairall",broken>0,55)
 g.text_b(Vector2(left+10,105),"Готовые планы",21,ui.FG)
 ui.button(w-173,68,143,"Ещё   %d / 2  ›"%(plan_page+1),"b:plans",false,46)
 for slot in 3:
  var i=slot+3*plan_page
  var y=120+slot*89
  var bill=price(i)
  var tint=ui.MINT if bill<=g.bag.get("Дерево",0) else ui.AMBER
  ui.tile(left+7,y,w-left-37,80,ui.PANEL)
  ui.mark(layouts[i][2],Vector2(left+40,y+39),35,ui.FG)
  g.text_b(Vector2(left+70,y+32),layouts[i][0],18,ui.FG)
  g.label(Vector2(left+70,y+59),layouts[i][1],15,ui.MUTED)
  g.label(Vector2(w-166,y+46),"%d дер.  ›"%bill,17,tint,126)
  ui.hot(left+7,y,w-left-37,80,"b:plan:"+str(i))
 var width=(w-100)/5.
 for i in 5:ui.button(30+i*(width+10),401,width,["План базы","Оборона","Ферма","Мастерская","Войти в 3D"][i],["base","shield","garden","craft","shelter"][i],i==4,56)

# Each operation works on the same plots as a manual tap. Re-evaluate on
# activation so a timer that expired since the last draw cannot be watered.
func plots(g,now):
 var rows=[[],[],[],[]]
 for b in g.extra.blocks.values():
  if b.hp<=0:continue
  if b.name=="Колодец" and b.time<=now:rows[0].append(b)
  if b.name!="Огород":continue
  if b.time==0:rows[1].append(b)
  elif b.time<=now:rows[3].append(b)
  elif not b.get("watered",false):rows[2].append(b)
 return rows
func tend(g,op):
 if g.page!="garden" or op<0 or op>3:return
 var now=Time.get_unix_time_from_system()
 var group=plots(g,now)[op]
 if not group.size():return g.tell("Сейчас нет работы")
 var needed=["","Семена","Вода",""][op]
 if needed and g.bag.get(needed,0)<group.size():return g.tell("Для всех грядок нужно   ·   %s × %d"%[needed,group.size()])
 for b in group:
  if op==0:
   g.add("Вода",3)
   b.time=now+120
  else:garden(g,b,now)
 g.kit.stash_extra()
 g.store()
 g.tell(["Вода +%d"%(3*group.size()),"Засеяно грядок   ·   %d"%group.size(),"Полито грядок   ·   %d"%group.size(),"Ягоды +%d     Семена +%d"%[(int(g.life.config.harvest)+g.run.benefit(4))*group.size(),group.size()]][op])
func farm_panel(g):
 var ui=g.ui
 var w=g.screen.x
 var now=Time.get_unix_time_from_system()
 var rows=plots(g,now)
 var beds=0
 var growing=0
 var eta=INF
 for b in g.extra.blocks.values():
  if b.name!="Огород" or b.hp<=0:continue
  beds+=1
  if b.time>now:
   growing+=1
   eta=minf(eta,b.time-now)
 ui.heading("Ферма","Грядки   %d    /    Растёт   %d    /    Готово   %d"%[beds,growing,rows[3].size()])
 for j in 3:
  var k=["Семена","Вода","Ягоды"][j]
  ui.item(k,Vector2(w-384+97*j,31),26)
  g.label(Vector2(w-364+97*j,37),str(int(g.bag.get(k,0))),16,ui.FG)
 var width=(w-76)*.5
 for i in 4:
  var x=30+(i%2)*(width+16)
  var y=77+i/2*147
  var n=rows[i].size()
  var title=["Колодцы","Пустые грядки","Без полива","Созревшие грядки"][i]
  var note=["Вода × 3 каждые 2 минуты","1 семя на грядку","Рост быстрее на 90 секунд","%d ягод и 1 семя с грядки"%(int(g.life.config.harvest)+g.run.benefit(4))][i]
  var text=["Взять воду   +%d"%(3*n),"Засеять   ·   Семена × %d"%n,"Полить   ·   Вода × %d"%n,"Собрать урожай"][i]
  var ready=n>0 and (i==0 or i==3 or g.bag.get("Семена" if i==1 else "Вода",0)>=n)
  ui.tile(x,y,width,134,ui.PANEL,ui.RIM)
  ui.item(["Вода","Семена","Фляга","Ягоды"][i],Vector2(x+38,y+40),41)
  g.text_b(Vector2(x+75,y+32),title,18,ui.FG)
  g.label(Vector2(x+75,y+56),note,15,ui.MUTED)
  g.text_b(Vector2(x+width-63,y+45),str(n),21,ui.MINT if n else ui.MUTED)
  if n:ui.button(x+13,y+73,width-26,text,"b:tend:"+str(i),ready,48)
  else:g.label(Vector2(x,y+105),"Ожидание урожая" if i==3 and growing else "Нет воды для сбора" if i==0 else "Нужна грядка" if not beds else "Нет работы",16,ui.MUTED,width)
 ui.button(30,389,183,"Штаб","estate",false,57)
 ui.button(224,389,204,"План фермы","b:farmplan",false,57)
 ui.button(w-239,389,209,"Мастерская","craft",false,57)
 if growing:g.label(Vector2(430,424),"Созреет через   "+g.radio.fmt(eta),16,ui.MINT,w-673)
