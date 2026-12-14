extends RefCounted
var g
var spot=Vector2.ZERO
var choice=0
var back="pets"
var state:
 get:return g.extra.trails
const NAMES=["Медпункт","Склад","Дозорная вышка"]
const GOODS=[["Аптечка",2],["Детали",8]]
func init(game):
 g=game
 g.extra.merge({"trails":{"enabled":false,"book":{}}})
func key():return str(g.place)
func record():return state.book.get(key(),[0,choice])
func step():return int(record()[0])
func cleared():return state.book.values().filter(func(item):return item[0]>=3).size()
func active():return state.enabled and step()<3 and state.book.has(key()) and not g.run.horde.active()
func station(n,route):return 2 if n==2 else (n+route)%2
func position(n,route):
 var post=g.view.land.posts[station(n,route)]
 for i in 32:
  var point=post+Vector2.RIGHT.rotated(i*2.4+g.place*.51)*(108+2*i)
  if not g.view.land.blocked(g.view.point(point),.79):return point
 return post+Vector2(0,102)
func locate():
 spot=position(step(),int(record()[1])) if state.enabled and step()<3 and state.book.has(key()) else Vector2.ZERO
func near():return active() and spot.distance_to(g.hero)<70
func lead():
 return g.hero.move_toward(g.locator.steer(spot),86)
func open():
 back=g.page if g.page in ["pets","estate","local",""] else "pets"
 choice=int(record()[1]) if step()>0 else 0
 g.until=0
 g.go("trail")
func action(k):
 if k=="open":return open()
 if k=="search":
  if g.page!="" or not near():return
  var r=record()
  r[0]=step()+1
  if step()==3:
   var goods=GOODS[int(r[1])]
   var feed=4 if g.life.built(g,"Вольер") else 2
   g.add(goods[0],goods[1])
   r.append(feed)
   g.add("Корм",feed)
   g.life.s.xp+=45
   state.slots=cleared()/4
   g.kit.stash_extra()
   state.enabled=false
   open()
  else:g.tell("След найден  ·  "+NAMES[station(step(),int(r[1]))])
  locate()
  g.tone(3)
  g.store()
  return
 if g.page!="trail":return
 match k:
  "left","right":
   if step()==0:choice=int(k=="right")
  "pause":
   state.enabled=false
   locate()
   g.store()
   g.go("")
  "go":
   if g.run.horde.active():return g.go("horde")
   if step()==3:return
   if step()==0:state.book[key()]=[0,choice]
   state.enabled=true
   g.story.state.started=false
   locate()
   g.store()
   g.go("")
func hud():
 if not active():return false
 if g.run.danger_time()<INF or g.extra.get("guard",0)>0:return true
 var ui=g.ui
 var x=g.screen.x*.5-154
 var close=near()
 var color=ui.AMBER if close else ui.MINT
 ui.tile(x,74,276,49,ui.GLASS,color)
 ui.mark("pets",Vector2(x+23,98),26,color)
 g.label(Vector2(x+45,94),"ПО СЛЕДУ    %d / 3"%(step()+1),12,color)
 var target=NAMES[station(step(),int(record()[1]))]
 g.text_b(Vector2(x+45,114),"Осмотреть" if close else target+"  ·  "+g.locator.distance(spot),15,ui.FG)
 ui.hot(x,74,276,49,"trail:search" if close else "trail:open")
 if not close:g.run.arrow(g.hero+g.hero.direction_to(g.locator.steer(spot))*120,ui.MINT)
 elif not g.pack.nearby() and g.promotion<=0:
  ui.button(g.screen.x*.5-115,g.screen.y-139,230,"Забрать груз" if step()==2 else "Взять след","trail:search",true,50)
 return true
func draw():
 var w=g.screen.x
 var ui=g.ui
 var x=round((w-960)*.5)
 var y=round((g.screen.y-480)*.5)
 var total=cleared()
 var n=step()
 var route=int(record()[1]) if n>0 else choice
 ui.heading("По следу",g.cfg.places[g.place])
 ui.mark("bag",Vector2(w-258,31),26,ui.FG)
 g.label(Vector2(w-235,38),"Места  +%d / 10"%(total/4),16,ui.MINT)
 ui.tile(x+30,y+79,368,368,Color("102d34"),ui.RIM)
 var offset=Vector2(x+48,y+97)
 for j in 9:
  var gap=j*41.5
  g.draw_line(offset+Vector2(gap,0),offset+Vector2(gap,332),Color("99cecb23"))
  g.draw_line(offset+Vector2(0,gap),offset+Vector2(332,gap),Color("99cecb23"))
 for o in g.view.land.obstacles:
  var size=o[1]*332*32/g.cfg.size
  g.rect(offset+o[0]*332*32/g.cfg.size-size,size*2,Color("497778"))
 var prev=offset+g.hero*332/g.cfg.size
 ui.mark("pets",prev,30,ui.FG)
 for i in 3:
  var point=offset+position(i,route)*332/g.cfg.size
  var tint=ui.MINT if i<n else ui.AMBER if i==n else ui.MUTED
  if i>=n:g.draw_dashed_line(prev,point,tint,2,7,true,true)
  elif i>0:g.draw_dashed_line(offset+position(i-1,route)*332/g.cfg.size,point,ui.MINT,1.5,7,true,true)
  g.draw_circle(point,15,tint,true,-1,true)
  g.label(point+Vector2(-13,6),str(i+1),16,ui.INK,26)
  prev=point
 var left=x+420
 g.text_b(Vector2(left,y+103),"Груз найден" if n==3 else "Выбери маршрут" if n==0 else "Собака взяла след",23,ui.FG)
 g.label(Vector2(left,y+132),"Пройдено   %d / 40     ·     +1 место за каждые 4"%total,16,ui.MUTED)
 ui.meter(left,y+145,508,5,total/40.,ui.MINT)
 for j in 2:
  var pos=left+j*260
  var col=ui.AMBER if j==route else ui.RIM
  ui.tile(pos,y+167,248,74,ui.PANEL,col)
  ui.item(GOODS[j][0],Vector2(pos+31,y+204),35)
  g.text_b(Vector2(pos+59,y+197),NAMES[j],17,ui.FG)
  g.label(Vector2(pos+59,y+222),"%s  × %d"%GOODS[j],15,ui.MINT if j==route else ui.MUTED)
  if n==0:ui.hot(pos,y+167,248,74,"trail:left" if j==0 else "trail:right")
 var line="Иди за собакой и осмотри три метки на местности."
 if n==3:line="Груз и корм в рюкзаке или резерве. Опыт  +45"
 elif n>0:line="Дальше   ·   "+NAMES[station(n,route)]+"   ·   Этап %d из 3"%(n+1)
 g.label(Vector2(left,y+275),line,17,ui.FG)
 g.label(Vector2(left,y+306),"Награда один раз за карту. Вольер удваивает корм.",16,ui.MUTED)
 if n==3:
  g.text_b(Vector2(left,y+345),"%s  × %d     ·     Корм  × %d"%[GOODS[route][0],GOODS[route][1],int(record()[2])],18,ui.MINT)
 if n<3:
  g.label(Vector2(left,y+338),"Корм  × %d     ·     Опыт  +45"%[4 if g.life.built(g,"Вольер") else 2],16,ui.MINT)
  if g.story.active():g.label(Vector2(left,y+367),"Начало поиска приостановит сюжет.",15,ui.AMBER)
 ui.button(left,y+391,190,"Отложить" if active() else "Спутники","trail:pause" if active() else "pets",false,56)
 ui.button(left+202,y+391,306,"Другая локация" if n==3 else "Продолжить" if n>0 else "Начать поиск","map" if n==3 else "trail:go",true,56)
