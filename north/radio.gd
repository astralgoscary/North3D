extends RefCounted
var g
var r
var s
var c
var track=0
var map_tab=0
var last_ms=0
var cache_pos=Vector2.ZERO
const BLUE=Color("69edff")
func init(game):
 g=game
 r=g.run
 s=r.s
 c=g.cfg
 var defaults={"scout":0,"signals":0,"prizes":[0,0,0],"done":0,"buys":[],"visit":0,"slot":-1,"mission":{},"caches":{},"total":0}
 s.merge(defaults)
 s.prizes[0]=s.claimed
 s.buys=s.buys.map(func(i):return int(i))
 last_ms=Time.get_ticks_msec()
 map_tab=g.place/8
func day():return int(s.time/c.day)+1
func visit():return int(s.time/(c.interval*c.day))
func present():return visit()>0 and fmod(s.time,c.interval*c.day)<c.day
func fmt(t):return "%02d:%02d"%[int(ceil(t))/60,int(ceil(t))%60]
func eta():
 var elapsed=fmod(s.time,c.interval*c.day)
 return fmt((c.day if present() else c.interval*c.day)-elapsed)
func clock():
 var t=int(fmod(s.time,c.day)*1440/c.day)
 return "День %d   %02d:%02d"%[day(),t/60,t%60]
func active():return not s.mission.is_empty() and s.time<s.mission.end
func kind():return int(s.mission.id) if active() else -1
func defn():return c.events[kind()]
func chained(id):return id>=0 and c.events[id].size()>5
func step():
 if not chained(kind()):return []
 return defn()[5][int(s.mission.phase)]
func fixed_site():return chained(kind()) or kind() in [0,3,4,5,7,9,12]
func payout(id):
 var index=int(c.events[id][6]) if chained(id) else 56+int(id/2)
 return 10+5*s.tech[index]
func stage_note():
 if s.mission.site!=g.place:return "Вернись через эфир"
 var part=step()
 return part[2]+("   %d/%d"%[int(s.mission.get("units",0)),part[1]] if part[1]>1 else "")
func advance_step(action,amount=1.):
 if not chained(kind()) or g.place!=s.mission.site:return
 var part=step()
 if part[0]!=action:return
 s.mission.units=s.mission.get("units",0.)+amount
 if s.mission.units+.0001<part[1]:return
 s.mission.units=0.
 s.mission.phase+=1
 s.mission.progress=s.mission.phase
 if s.mission.phase>=defn()[2]:
  complete()
  return
 locate()
 if step()[0] in ["kill","pet","dash"]:reinforce()
 g.tell("Этап %d   ·   "%(int(s.mission.phase)+1)+step()[2])
 g.tone(3)
 g.store()
func reinforce():
 for j in 5:
  if g.mobs.size()>=40:break
  var at=g.hero+Vector2.RIGHT.rotated(j*TAU/5)*180
  r.spawn(g.view.land.collide(at.clamp(Vector2.ONE*24,Vector2.ONE*(c.size-24))))
  g.mobs.back().alert=12
func landmark(index):
 # Different points on the perimeter, with a search for an unobstructed landing.
 for j in 32:
  var p=Vector2.ONE*c.size*.5+Vector2.RIGHT.rotated((index+j)*2.39996)*(c.size*.34+48*(j%4))
  if not g.view.land.blocked(g.view.point(p),.76):return p
 return Vector2.ONE*c.size*.5
func locate():
 cache_pos=landmark(g.place*13+day()*5)
 r.event_pos=Vector2.ZERO
 if chained(kind()) and s.mission.site==g.place:
  if step()[0] in ["visit","return","hold"]:
   var offset=0 if step()[0]=="return" else int(s.mission.phase)
   r.event_pos=landmark(int(s.slot)*7+offset)
 elif active() and kind() in [0,3,4,5,7,9,12] and s.mission.site==g.place:
  r.event_pos=r.rig if kind()==12 else landmark(int(s.slot)*7+int(s.mission.phase))
func has_cache():return s.caches.get(str(g.place),0)!=day()
func begin(slot):
 s.slot=slot
 var id=slot%c.events.size()
 s.mission={"id":id,"site":g.place,"phase":0,"progress":0.0,"end":c.first_event+slot*c.event+c.duration}
 locate()
 if chained(id) and step()[0] in ["kill","pet","dash"]:reinforce()
 if id in [1,7,12,15]:
  var center=g.hero if id in [1,15] else r.event_pos
  for j in 8:
   if g.mobs.size()>=40:break
   var pt=(center+Vector2.RIGHT.rotated(j*PI/4)*(275 if id==1 else 95)).clamp(Vector2.ONE*20,Vector2.ONE*(c.size-20))
   r.spawn(g.view.land.collide(pt))
   g.mobs.back().alert=15
 g.tell("Эфир %02d • "%(id+1)+c.events[id][0])
 g.tone(3)
 g.store()
func advance(dt):
 var old_day=day()
 var old_present=present()
 var old_oil=int(s.time/c.oil)
 s.time+=dt
 g.fort.tick()
 var cycles=int(s.time/c.oil)-old_oil
 if cycles>0:g.add("Нефть",cycles*s.pumps.size()*(1+s.tech[5]))
 if day()!=old_day:
  locate()
  r.daily_reset()
 if s.visit!=visit():
  s.visit=visit()
  s.buys=[]
 if not s.mission.is_empty() and not active():
  s.mission={}
  locate()
 if s.time>=c.first_event:
  var slot=int((s.time-c.first_event)/c.event)
  if slot!=s.slot and fmod(s.time-c.first_event,c.event)<c.duration:begin(slot)
 if old_present!=present():
  g.tell("Марта приехала в убежище!" if present() else "Марта уехала до следующего визита")
  g.store()
func update_time():
 var now=Time.get_ticks_msec()
 if g.page in ["","shelter"]:advance(max(0,now-last_ms)/1000.0)
 last_ms=now
func progress(type,amount=1):
 if chained(kind()):
  match type:
   2:advance_step("loot")
   11:advance_step("craft")
   13:advance_step("dash")
   14:advance_step("pet")
  return
 if kind()!=type:return
 s.mission.progress+=amount
 if s.mission.progress<defn()[2]:return
 complete()
func complete():
 var d=defn()
 g.add(d[3],d[4])
 r.practice(5)
 var coins=payout(kind())+r.benefit(5)
 g.add("Монеты",coins)
 g.life.s.xp+=60
 s.signals+=10
 s.total+=1
 s.mission={}
 r.event_pos=Vector2.ZERO
 g.tell("Готово • %s × %d   +%d монет"%[d[3],d[4],coins])
 g.tone(3)
 g.store()
func kill(at):
 if chained(kind()):
  advance_step("kill")
  return
 if kind()==7 and r.event_pos!=Vector2.ZERO and at.distance_to(r.event_pos)<205:progress(7)
 elif kind()==1:progress(1)
 elif kind()==6:progress(6)
func field(dt):
 if has_cache() and g.hero.distance_to(cache_pos)<47:
  s.caches[str(g.place)]=day()
  s.scout+=15
  g.routes.add(2)
  g.add("Монеты",12)
  g.add(c.materials[g.place],3)
  var plan=g.life.discover(g)
  g.tell("Новый чертёж • "+plan if plan else "Тайник • +15 разведки и 12 монет")
  g.store()
 if not active() or r.event_pos==Vector2.ZERO:return
 if chained(kind()):
  if g.hero.distance_to(r.event_pos)<78:
   advance_step(step()[0],dt if step()[0]=="hold" else 1.)
  return
 if kind()==5:g.life.irradiate(g,dt*.26)
 if g.hero.distance_to(r.event_pos)>(102 if kind()==3 else 56):return
 match kind():
  0:progress(0)
  3:progress(3,dt)
  4,9:
   s.mission.phase+=1
   progress(kind())
   locate()
  5:
   g.life.s.rad=0
   progress(5)
func score():return [g.life.s.xp,s.scout,s.signals][track]
func level():return min(50,int(score()/c.tracks[track][2]))
func prize(i):
 var item=c.tracks[track][3][i%5]
 return [item[0],item[1]*(3 if track!=0 and i%10==9 else 1)]
func claim_all():
 var count=g.ui.awards()
 if count<=0:return
 var previous=track
 for i in 3:
  track=i
  claim(false)
 track=previous
 g.kit.stash_extra()
 g.store()
 g.tell("Получено наград   ·   %d"%count)
func claim(save=true):
 while s.prizes[track]<level():
  var reward=prize(int(s.prizes[track]))
  g.add(reward[0],reward[1])
  s.prizes[track]+=1
 s.claimed=s.prizes[0]
 if save:g.store()
func lot(i):return c.stock[(int(visit()-1)*4+i)%c.stock.size()]
func buy(i):
 if not present() or i<0 or i>=7:return
 var good=lot(i) if i<4 else c.special[i-4]
 var price=good[2] if i<4 else good[1]
 if i in s.buys or (i>=4 and g.bag.get(good[0],0)>0):return g.tell("Уже куплено")
 if g.bag.get("Монеты",0)<price:return g.tell("Не хватает монет")
 g.bag["Монеты"]-=price
 g.add(good[0],good[1] if i<4 else 1)
 s.buys.append(i)
 s.signals+=5
 g.tell("Получено • "+good[0])
 g.store()
func season():
 for i in 3:
  g.btn(34+i*205,67,193,c.tracks[i][0],"ctrack:"+str(i),i==track,45)
 var ui=g.ui
 ui.meter(667,87,g.screen.x-710,8,1. if level()>=50 else fmod(score(),c.tracks[track][2])/c.tracks[track][2],ui.MINT)
 g.label(Vector2(35,142),"%s   •   %d очк. за уровень"%[c.tracks[track][1],c.tracks[track][2]],17,BLUE)
 for i in 10:
  var j=r.pass_tab*10+i
  var reward=prize(j)
  var x=36+(i%5)*(g.screen.x-64)/5
  var y=161+floor(i/5.0)*102
  var width=(g.screen.x-98)/5
  var claimed=j<s.prizes[track]
  var ready=not claimed and j<level()
  var hue=ui.MINT if claimed else ui.AMBER if ready else ui.MUTED
  ui.tile(x,y,width,93,Color("413724") if ready else ui.PANEL,hue if ready else ui.RIM)
  ui.mark("check" if claimed else "star" if ready else "pass",Vector2(x+20,y+19),20,hue)
  g.text_b(Vector2(x+38,y+25),"Ур. %d"%(j+1),15,hue)
  ui.item(reward[0],Vector2(x+29,y+61),37)
  g.label(Vector2(x+55,y+57),reward[0],14,ui.FG)
  g.text_b(Vector2(x+55,y+78),"× %d"%reward[1],15,hue)
  if ready:ui.hot(x,y,width,93,"claim")
 g.btn(36,382,245,"Забрать в сезоне" if level()>s.prizes[track] else "Нет новых наград","claim",level()>s.prizes[track])
 g.btn(300,382,185,"Далее   %d/5"%(r.pass_tab+1),"nextpass")
 var count=ui.awards()
 if count>0:g.btn(g.screen.x-368,382,332,"Все сезоны   ·   Забрать %d"%count,"all_tracks",true)
func store_page():
 if not present():
  g.label(Vector2(35,136),"Марта будет в убежище через "+eta(),25,g.GOLD)
  g.label(Vector2(35,186),"Она приезжает каждые 5 суток и остаётся на один игровой день.",19)
  g.label(Vector2(35,224),"Таймер идёт на вылазках и при прогулке по убежищу.",18)
  g.btn(35,294,244,"Местный рынок","trade")
  return
 for i in 7:
  var item=lot(i) if i<4 else c.special[i-4]
  var name=item[0]+(" × %d"%item[1] if i<4 else "")
  var sold=i in s.buys or (i>=4 and g.bag.get(item[0],0)>0)
  var details="Одна партия за визит" if i<4 else item[2]
  r.card(i,name+("  •  Куплено" if sold else "   /   %d мон."%(item[2] if i<4 else item[1])),details,"cbuy:"+str(i),not sold)
 g.btn(35,402,232,"К фургону","shelter")
func upcoming():
 var slot=maxi(0,int(floor((s.time-c.first_event)/c.event))+1)
 return [slot%c.events.size(),maxf(0.,c.first_event+slot*c.event-s.time)]
func bulletin():
 var ui=g.ui
 var w=g.screen.x
 var x=round(w*.605)
 var gap=w-x-30
 var next=upcoming()
 var is_live=active()
 var d=defn() if is_live else c.events[next[0]]
 var accent=ui.MINT if is_live else ui.AMBER
 ui.tile(30,79,x-46,236,ui.PANEL)
 ui.mark("radio",Vector2(62,110),26,accent)
 g.text_b(Vector2(87,116),"В ЭФИРЕ" if is_live else "СЛЕДУЮЩИЙ СИГНАЛ",15,accent)
 var remaining=s.mission.end-s.time if is_live else next[1]
 g.label(Vector2(x-186,116),("Осталось  " if is_live else "Через  ")+fmt(remaining),16,accent,150)
 g.text_b(Vector2(51,153),d[0],23,ui.FG)
 var detail=d[1]
 if is_live and chained(kind()):detail="Этап %d из %d   ·   "%[s.mission.phase+1,d[2]]+stage_note()
 g.label(Vector2(51,184),detail,16,ui.FG)
 var prog=s.mission.progress if is_live else 0.
 ui.tile(51,201,x-158,6,ui.INK,Color.TRANSPARENT)
 if prog>0:g.rect(Vector2(51,201),Vector2((x-158)*clampf(prog/d[2],0.,1.),6),accent)
 g.label(Vector2(x-101,210),"%d / %d"%[prog,d[2]],15,accent,65)
 ui.item(d[3],Vector2(63,235),22)
 g.label(Vector2(84,241),"%s × %d   ·   %d монет   ·   60 опыта"%[d[3],d[4],payout(kind() if is_live else next[0])+r.benefit(5)],16,ui.AMBER)
 var where=int(s.mission.site) if is_live and fixed_site() else g.place
 ui.button(50,254,x-86,"В путь  ·  "+c.places[where] if is_live else "Вернуться на вылазку","cmap:"+str(where) if g.place!=where else "",true,48)
 ui.tile(30,328,x-46,71,ui.PANEL)
 ui.mark("box",Vector2(64,363),32,Color("d6aeff"))
 g.text_b(Vector2(94,357),"Тайник дня",18,ui.FG)
 g.label(Vector2(94,382),c.places[g.place],15,ui.MUTED)
 g.label(Vector2(x-175,369),"%d м"%ceili(g.hero.distance_to(cache_pos)/32) if has_cache() else "Найден",17,ui.MINT,135)
 var raid=r.horde
 var info=[
  ["horde","Орда",raid.eta(),"Продолжить бой" if raid.active() else "Подготовиться к трём волнам",ui.RED],
  ["vendor","Марта",eta(),"На базе  ·  до отъезда" if present() else "Торговец  ·  до приезда",ui.AMBER],
  ["shield","Рейдеры",fmt(g.fort.remaining()),"Защита базы  ·  %d"%g.fort.strength(),ui.MINT]]
 for j in 3:
  var row=info[j]
  var y=79+j*111
  ui.tile(x,y,gap,98,ui.PANEL)
  ui.mark(row[0],Vector2(x+31,y+31),29,row[4])
  g.text_b(Vector2(x+56,y+38),row[1],19,ui.FG)
  g.label(Vector2(w-157,y+37),row[2],16,row[4],110)
  g.label(Vector2(x+21,y+75),row[3],15,ui.MUTED)
  ui.mark("next",Vector2(w-59,y+70),22,ui.MUTED)
  ui.hot(x,y,gap,98,row[0])
 ui.button(30,411,x-46,"Пропуски  ·  Завершено событий "+str(s.total),"pass",false,48)
 ui.button(x,411,gap,"Карта","map",false,48)
func hud():
 if g.fort.remaining()<=g.cfg.day and not present():g.btn(g.screen.x-366,129,195,"Рейд • "+fmt(g.fort.remaining()),"shield",true,43)
 var x=g.screen.x-366
 var t=clock()
 if active():t="Эфир  •  "+fmt(s.mission.end-s.time)
 if g.ui.minimal():
  var left=g.screen.x-343
  g.ui.tile(left,12,153,50,g.ui.GLASS)
  g.ui.mark("radio",Vector2(left+20,37),21,g.GOLD if active() else g.ui.MUTED)
  g.label(Vector2(left+35,42),fmt(s.mission.end-s.time) if active() else t,15,g.GOLD if active() else g.WHITE,112)
  g.ui.hot(left,12,153,50,"radio")
 else:g.btn(x,77,195,t,"radio",active(),45)
 if present():g.btn(x,129,195,"Марта • "+eta(),"vendor",true,43)
 if active() and (not g.locator.current() or (g.ui.minimal() and g.life.s.rad<=0)):
  var d=defn()
  g.ui.tile(20,164,255,60,g.ui.GLASS)
  g.text_b(Vector2(33,187),d[0]+"    %d/%d"%[s.mission.progress,d[2]],14,BLUE)
  if chained(kind()):
   g.label(Vector2(33,210),stage_note(),14,g.WHITE)
   g.ui.hot(20,164,255,60,"radio")
   return
  g.label(Vector2(33,210),["Найди голубой ящик","Победи 8 врагов","Собери ресурсы","Оставайся у маяка","Найди три ящика","Забери фильтр","Победи 6 врагов","Бой у маяка","Используй медикаменты","Найди узлы","Собери кусты ягод","Создай два предмета","Бой у качалки","Рывок вблизи врага","Атаки питомца","Переживи затмение"][kind()] if r.event_pos!=Vector2.ZERO or kind() not in [0,3,4,5,7,9,12] else "Открой эфир и вернись",15)

