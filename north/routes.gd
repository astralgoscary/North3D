extends RefCounted
var cfg=JSON.parse_string(FileAccess.get_file_as_string("res://routes.json"))
var g
var s
var cursor=0
var pending=-1
func init(game):
 g=game
 g.extra.merge({"routes":{"progress":{},"coins":0,"owned":[0],"paint":0,"sectors":{}}})
 s=g.extra.routes
 s.owned=s.owned.map(func(i):return int(i))
 s.paint=int(s.paint)
 cursor=s.paint
func current():return int(cfg.sites[g.place])
func total(i):return int(cfg.targets[int(cfg.sites[i])])
func count(i):return int(s.progress.get(str(i),0))
func done(i):return count(i)>=total(i)
func objective(i):
 if done(i):return "Маршрут пройден"
 return "%s  %d/%d"%[cfg.objectives[int(cfg.sites[i])],count(i),total(i)]
func add(id,n=1):
 if current()!=id or done(g.place) or n<=0:return
 var code=str(g.place)
 s.progress[code]=mini(total(g.place),count(g.place)+n)
 if done(g.place):
  s.coins+=cfg.reward
  g.life.s.xp+=cfg.xp
  g.tell("Маршрут пройден   +%d коинов   +%d опыта"%[cfg.reward,cfg.xp])
  g.store()
func sector():
 if current()!=6 or done(g.place):return
 var p=g.hero-Vector2.ONE*g.cfg.size*.5
 if absf(p.x)<150 or absf(p.y)<150:return
 var key="%d-%d"%[g.place,int(p.x>0)+2*int(p.y>0)]
 if s.sectors.has(key):return
 s.sectors[key]=true
 add(6)
func paint():
 return cfg.paints[cursor if g.page=="styles" else s.paint]
func act(k):
 if k.begins_with("color"):
  cursor=int(k.substr(5))
  pending=-1
 elif k=="prev" or k=="next":
  cursor=posmod(cursor+(1 if k=="next" else -1),cfg.paints.size())
  pending=-1
 elif k=="apply":
  if not cursor in s.owned:
   var price=cfg.paints[cursor][3]
   if s.coins<price:return g.tell("Коины выдаются за маршруты на картах")
   if pending!=cursor:
    pending=cursor
    return
   s.coins-=price
   s.owned.append(cursor)
  pending=-1
  s.paint=cursor
  g.store()
 g.view.change_outfit()
func draw():
 var ui=g.ui
 var w=g.screen.x
 var row=paint()
 ui.tile(25,22,391,435,ui.GLASS)
 g.text_b(Vector2(47,65),"Облики",26,ui.FG)
 ui.mark("star",Vector2(272,58),23,ui.AMBER)
 g.label(Vector2(292,64),"%d коинов"%s.coins,16,ui.AMBER)
 g.label(Vector2(48,107),"Маршруты  ·  %d / %d"%[s.progress.keys().filter(func(i):return done(int(i))).size(),cfg.sites.size()],16,ui.MUTED)
 g.text_b(Vector2(48,142),g.cfg.places[g.place],18,ui.FG)
 g.label(Vector2(48,170),objective(g.place),16,ui.MINT)
 g.label(Vector2(48,197),["Собери любые 7 объектов","Побеждай в этом районе","Фиолетовый ящик на карте","Пусть питомец нанесёт последний удар","Найди две синие бочки","Найди два ягодных куста","Посети четыре угла карты","Собирай детали за победы"][current()] if not done(g.place) else "Награда получена",14,ui.MUTED)
 ui.button(46,217,349,"Карта  ·  +%d коинов за маршрут"%cfg.reward,"map",false,46)
 ui.button(46,285,55,"‹","style:prev")
 ui.button(340,285,55,"›","style:next")
 g.label(Vector2(104,316),row[0],19,ui.FG,233)
 for i in cfg.paints.size():
  var pos=Vector2(51+i*36,360)
  g.draw_circle(pos,10,Color(cfg.paints[i][1]),true,-1,true)
  ui.hot(pos.x-18,pos.y-21,36,42,"style:color"+str(i))
  if i==cursor:g.draw_arc(pos,13,0,TAU,24,ui.AMBER,2,true)
 var caption="Выбрано" if cursor==s.paint else "Надеть" if cursor in s.owned else ("Подтвердить" if pending==cursor else "Открыть")+"  ·  %d коинов"%row[3]
 ui.button(46,387,349,caption,"style:apply",s.paint!=cursor)
