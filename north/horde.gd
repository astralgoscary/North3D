extends RefCounted

# Between attacks, the clock runs with the campaign. In combat, only time
# spent on the field counts, so a paused game cannot cost the player a wave.
const INTERVAL=600.0
const DEADLINE=55.0
const PAUSE=5.0
const WAVES=[[0,1,0],[1,6,3,1,4],[7,1,4,8,3,1,2]]
const NAMES=["Разведка","Преследование","Прорыв"]
var g
var s
var restore_wave=false

func init(game):
 g=game
 var run=g.run.s
 run.merge({"horde":{}})
 s=run.horde
 s.merge({"due":run.time+INTERVAL,"wins":0,"losses":0,"wave":0,"rest":0.0,"left":0.0,
          "hp":[],"last":"Орда ещё не подходила к базе","cover":0,"warned":false})
 for key in ["wins","losses","wave","cover"]:s[key]=int(s[key])
 restore_wave=active()

func active():return s.wave>0
func remaining():return maxf(0,s.due-g.run.s.time)
func eta():return "Волна %d/3"%s.wave if active() else g.radio.fmt(remaining())
func cover():return mini(30,int(g.fort.strength()/4))
func prize():return 30+5*g.run.z()
func threat():return 45+10*g.run.z()+mini(40,5*s.wins)
func defeated_count():
 var n=0
 for value in s.hp:
  if value<=0:n+=1
 return n
func damage():
 var total=WAVES[0].size()+WAVES[1].size()+WAVES[2].size()
 var defeated=0
 if active():
  for i in s.wave-1:defeated+=WAVES[i].size()
  defeated+=defeated_count()
 var pressure=ceili(float(total-defeated)*threat()/total)
 return maxi(0,pressure-int(g.fort.strength()))

func command(id):
 if id==0:
  if not active():begin()
  g.go("")
 elif id==1 and active():
  finish(false)
  g.go("shield")

func begin():
 if active():return
 s.wave=1
 s.cover=cover()
 s.warned=false
 launch()

func launch():
 s.rest=0.
 s.left=DEADLINE
 s.hp=[]
 for kind in WAVES[s.wave-1]:
  var base=g.cfg.mobs[kind][1]*(1+g.run.z()*.3)
  s.hp.append(ceilf(base*(1.-s.cover*.01)))
 deploy()
 g.tell("Орда  •  Волна %d / 3  •  "%s.wave+NAMES[s.wave-1])
 g.tone(3)
 g.store()

func deploy():
 restore_wave=false
 # Keep the same scene budget as radio events, including on a crowded map.
 var overflow=g.mobs.size()+s.hp.size()-defeated_count()-40
 if overflow>0:
  for e in g.mobs.duplicate():
   if e.boss>=0 or e.has("raid"):continue
   dismiss(e)
   overflow-=1
   if overflow<=0:break
 for j in s.hp.size():
  if s.hp[j]<=0:continue
  var at=g.hero
  for attempt in 12:
   var a=j*TAU/s.hp.size()+s.wave*.77+attempt*2.4
   var p=g.hero+Vector2.RIGHT.rotated(a)*(206+31*(j%3))
   if p.x<20 or p.y<20 or p.x>g.cfg.size-20 or p.y>g.cfg.size-20:continue
   at=g.view.land.collide(p)
   if g.view.land.clear_view(at,g.hero):break
  if at==g.hero:at=g.view.land.collide(g.hero.move_toward(Vector2.ONE*g.cfg.size*.5,206))
  g.run.spawn(at,-1,WAVES[s.wave-1][j])
  var enemy=g.mobs.back()
  enemy.raid=j
  enemy.max=ceilf(enemy.max*(1.-s.cover*.01))
  enemy.hp=s.hp[j]
  enemy.mode="hunt"
  enemy.facing=at.direction_to(g.hero)
  enemy.last=g.hero

func dismiss(enemy):
 if enemy.has("model") and is_instance_valid(enemy.model):enemy.model.queue_free()
 g.mobs.erase(enemy)

func tick(dt):
 if g.hp<=0:return
 if not active():
  if remaining()<=0:begin()
  elif remaining()<=60 and not s.warned:
   s.warned=true
   g.tell("Орда приближается • проверь запасы")
  return
 if s.rest>0:
  s.rest=maxf(0,s.rest-dt)
  if s.rest==0:
   s.wave+=1
   launch()
  return
 if restore_wave:deploy()
 # Damage and kills are recorded in campaign.hit before any nested save.
 if defeated_count()==s.hp.size():
  if s.wave==WAVES.size():finish(true)
  else:
   s.rest=PAUSE
   g.tell("Волна отбита • передышка 5 с")
   g.store()
  return
 s.left=maxf(0,s.left-dt)
 if s.left<=0:finish(false)

func finish(won):
 if not active():return
 for e in g.mobs.duplicate():
  if e.has("raid"):dismiss(e)
 if won:
  s.wins+=1
  g.add("Монеты",prize())
  g.add("Плата",1)
  g.life.s.xp+=90
  s.last="Орда отбита • +%d монет, 1 плата, 90 опыта"%prize()
  g.tone(3)
 else:
  s.losses+=1
  var risk=damage()
  var loss=0
  var walls=["Стена","Ворота","Дверь","Окно"]
  var blocks=g.extra.blocks.values()
  blocks.sort_custom(func(a,b):return a.name in walls and not b.name in walls)
  for block in blocks:
   if risk<=0:break
   var amount=mini(risk,maxi(0,int(block.hp)))
   block.hp-=amount
   risk-=amount
   loss+=amount
  s.last="Орда у стен • урон базе %d"%loss if loss else "Орда ушла • постройки целы"
 s.wave=0
 s.hp=[]
 s.rest=0.
 s.left=0.
 s.due=g.run.s.time+INTERVAL
 restore_wave=false
 g.tell(s.last)
 g.store()

func hud():
 if not active() and remaining()>60:return
 var ui=g.ui
 var x=(g.screen.x-264)*.5-18
 var color=ui.MINT if s.rest>0 else ui.RED
 ui.tile(x,12,264,50,ui.GLASS,color)
 ui.mark("shield",Vector2(x+23,37),26,color)
 var text="Орда через "+eta()
 if active():
  text="Орда %d/3  •  %d/%d  •  "%[s.wave,defeated_count(),s.hp.size()]+g.radio.fmt(s.left)
  if s.rest>0:text="Следующая волна  •  %d с"%ceili(s.rest)
 g.label(Vector2(x+41,42),text,16,ui.FG,204)
 ui.hot(x,12,264,50,"horde")
 if active() and s.rest<=0:
  var nearest=g.nearest(g.mobs.filter(func(e):return e.has("raid")),g.hero,3000)
  if nearest:g.run.arrow(nearest.pos,ui.MINT)

func draw():
 var ui=g.ui
 var w=g.screen.x
 var x=w*.51
 var right=w-x-30
 ui.heading("Орда","Отбито  %d     /     Прорывы  %d     /     "%[s.wins,s.losses]+("Идёт бой" if active() else "До атаки  "+eta()))
 ui.tile(30,77,x-44,296,ui.PANEL)
 ui.tile(x,77,right,296,ui.PANEL)
 g.text_b(Vector2(52,112),"Перехват  /  "+g.cfg.places[g.place],19,ui.FG)
 g.label(Vector2(52,140),"Каждые 10 минут. На волну даётся 55 с.",16,ui.MUTED)
 for j in WAVES.size():
  var y=161+55*j
  var done=active() and (j+1<s.wave or (j+1==s.wave and s.rest>0))
  var live=j+1==s.wave and not done
  var col=ui.MINT if done else ui.AMBER if live else ui.MUTED
  ui.tile(51,y,x-84,48,ui.INK,col if live else ui.FAINT)
  ui.mark("check" if done else "shield",Vector2(76,y+24),24,col)
  g.text_b(Vector2(100,y+30),"%02d   "%(j+1)+NAMES[j],16,ui.FG)
  var line="Врагов  %d"%WAVES[j].size()
  if done:line="Отбита"
  elif live:line="%d / %d    "%[defeated_count(),s.hp.size()]+g.radio.fmt(s.left)
  g.label(Vector2(x-170,y+30),line,15,col,125)
 g.label(Vector2(52,351),"Мятная стрелка указывает на ближайшего врага.",15,ui.MUTED)
 ui.mark("base",Vector2(x+34,106),26,ui.MINT)
 g.text_b(Vector2(x+58,113),"Защита базы   /   %d"%g.fort.strength(),20,ui.FG)
 g.label(Vector2(x+22,146),"Укрепления снижают здоровье орды на %d%%."%[s.cover if active() else cover()],15,ui.MINT)
 g.label(Vector2(x+22,175),"За каждого побеждённого врага урон базе ниже.",15,ui.MUTED)
 g.label(Vector2(x+22,203),"При отступлении или поражении  •  до %d урона"%damage(),15,ui.RED)
 g.rect(Vector2(x+22,223),Vector2(right-44,1),ui.FAINT)
 g.text_b(Vector2(x+22,254),"Награда за три волны",18,ui.AMBER)
 for j in 3:
  var xx=x+36+j*(right-34)/3
  ui.mark(["coin","chip","star"][j],Vector2(xx,284),25,ui.AMBER)
  g.label(Vector2(xx+20,290),["%d монет"%prize(),"1 плата","90 опыта"][j],15,ui.FG)
 g.label(Vector2(x+22,346),s.last,15,ui.MUTED)
 ui.button(30,394,190,"Оборона","shield")
 ui.button(230,394,190,"Отступить" if active() else "Рюкзак","chorde:1" if active() else "bag")
 ui.button(x,394,right,"Вернуться в бой" if active() else "Вызвать орду сейчас","chorde:0",true)
