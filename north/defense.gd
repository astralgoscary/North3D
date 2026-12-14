extends RefCounted
var g
var s
var period
var stages=["Лагерь","Частокол","Форт","Бункер"]
func init(game):
 g=game
 period=g.cfg.day*15
 g.extra.merge({"fort":{"level":0,"round":int(g.run.s.time/period),"last":"Атак пока не было","wave":0,"warn":0}})
 s=g.extra.fort
 s.level=int(s.level)
func strength():
 var v=[0,21,56,105][s.level]
 var power_on=g.life.powered(g)
 for b in g.extra.blocks.values():
  if power_on and b.name=="Турель" and b.hp>0:v+=int(g.life.config.boost)
  var i=["Турель","Ловушка","Стена","Ворота","Дверь"].find(b.name)
  if i>=0 and b.hp>0:v+=3*int(b.tier)*g.run.s.tech[51+i]
  if b.hp>0:v+=int(b.tier)*{"Турель":60,"Ловушка":23,"Стена":8,"Ворота":15,"Дверь":5,"Окно":4}.get(b.name,0)
 return v
func costs():
 return [{"Дерево":18,"Камень":8},{"Доски":6,"Металлолом":15,"Детали":20},{"Железо":10,"Топливо":8,"Плата":3,"Детали":45},{}][s.level]
func upgrade():
 if s.level>=3:return
 var bill=costs()
 for k in bill:
  if g.bag.get(k,0)<bill[k]:return g.tell("Требуется • "+k)
 for k in bill:g.bag[k]-=bill[k]
 s.level+=1
 g.tell("Готово • "+stages[s.level])
 g.store()
func power():return 90+20*g.run.z()+min(150,15*s.round)
func remaining():return period-fmod(g.run.s.time,period)
func tick():
 if remaining()<=g.cfg.day and s.warn!=s.round+1:
  s.warn=s.round+1
  g.tell("Рейдеры будут у стен через "+g.radio.fmt(remaining()))
 if s.round<int(g.run.s.time/period):
  var damage=max(0,power()-strength())
  s.round=int(g.run.s.time/period)
  s.wave=g.run.s.time+60
  var loss=0
  var count=0
  var blocks=g.extra.blocks.values()
  blocks.sort_custom(func(a,b):return int(a.name in ["Стена","Ворота","Дверь"])>int(b.name in ["Стена","Ворота","Дверь"]))
  for b in blocks:
   if damage<=0:break
   if b.hp<=0:continue
   var amount=min(damage,b.hp)
   b.hp-=amount
   damage-=amount
   loss+=amount
   count+=1
  if loss==0 and damage==0:
   s.last="Рейд отражён • +25 монет"
   g.add("Монеты",25)
  else:s.last="Повреждено построек %d  /  Урон %d"%[count,loss] if count else "Налёт на пустой участок"
  if g.page=="shelter":g.view.visit()
  g.tell(s.last)
  g.store()
func draw():
 var ui=g.ui
 var w=g.screen.x
 ui.heading("Оборона", "Рейд через "+g.radio.fmt(remaining())+"   •   Каждые 15 суток")
 ui.tile(30,82,w*.47,292,ui.PANEL)
 ui.mark("shield",Vector2(86,142),64,ui.AMBER)
 g.text_b(Vector2(142,136),stages[s.level],25,ui.FG)
 g.label(Vector2(142,164),"Уровень "+str(s.level+1)+" из 4",16,ui.MUTED)
 g.label(Vector2(52,216),"Защита %d     /     Рейдеры %d"%[strength(),power()],20)
 var width=w*.47-48
 g.rect(Vector2(52,238),Vector2(width,10),Color("d96543"))
 g.rect(Vector2(52,238),Vector2(width*minf(1.0,float(strength())/power()),10),ui.MINT)
 g.label(Vector2(52,300),s.last,16,ui.AMBER)
 var shortage=power()-strength()
 g.label(Vector2(52,338),"До полной защиты   ·   %d"%shortage if shortage>0 else "Запас защиты   +%d"%(-shortage),17,ui.AMBER if shortage>0 else ui.MINT)
 var x=w*.53
 ui.tile(x-10,82,w-x-20,292,ui.PANEL)
 x+=12
 var bill=costs()
 g.text_b(Vector2(x,120),"Улучшение • "+stages[min(3,s.level+1)] if s.level<3 else "Убежище укреплено",21,ui.FG)
 var i=0
 for k in bill:
  ui.item(k,Vector2(x+15,149+i*37),25)
  var have=g.bag.get(k,0)
  g.label(Vector2(x+46,156+i*37),"%s     %d / %d"%[k,have,bill[k]],18,ui.MINT if have>=bill[k] else ui.FG)
  i+=1
 if s.level<3:ui.button(x,303,w-x-49,"Улучшить","fortify",true)
 else:
  ui.mark("shield",Vector2(x+53,207),78,ui.MINT)
  g.label(Vector2(x+112,214),"Высший уровень",19,ui.MINT)
  ui.button(x,303,w-x-49,"В штаб","estate",false)
 var span=(w-96.)/4
 for j in 4:
  ui.button(30+(span+12)*j,395,span,["Строительство","В убежище","Штаб","Орда  ·  "+g.run.horde.eta()][j],["base","shelter","estate","horde"][j],j==1 or (j==3 and g.run.horde.active()))
