extends RefCounted
var g
var data=JSON.parse_string(FileAccess.get_file_as_string("res://story.json"))
var art=preload("res://last_bus.svg")
var back=""
var read_at=-1
var spot=Vector2.ZERO
var state:
 get:return g.extra.story
func init(game):
 g=game
 g.extra.merge({"story":{"chapter":0,"started":false,"progress":0.,"choices":{},"day":0}})
func index():return int(state.chapter)
func ended():return index()>=data.chapters.size()
func active():return state.started and not ended()
func here(i):
 if i in [4,5] and state.choices.get("3",0)==1:return 9
 return int(data.chapters[i][3])
func row():return data.chapters[mini(index(),14)]
func value():
 match row()[4]:
  "dog":return int(not g.pack.s.list.is_empty())
  "fire":return int(g.life.built(g,"Костёр"))
 return state.progress
func ready():return active() and value()>=row()[5]
func have_marker():
 return active() and not ready() and g.place==here(index()) and row()[4] in ["find","hold"] and not g.run.horde.active()
func locate():
 spot=Vector2.ZERO
 if active() and g.place==here(index()):
  spot=g.radio.landmark(43+index()*17)
func open():
 back=g.page if g.page in ["tasks","hub",""] else ""
 read_at=-1
 g.until=0
 g.go("story")
func progress(kind,n=1):
 if not active() or g.place!=here(index()) or row()[4]!=kind or ready() or g.run.horde.active():return
 state.progress=minf(row()[5],state.progress+n)
 if ready():
  g.tone(3)
  g.tell("Сюжет  ·  Получено сообщение")
  g.store()
func tick(dt):
 if have_marker() and row()[4]=="hold" and spot.distance_to(g.hero)<data.radius:
  progress("hold",dt)
func action(key):
 if key=="open":
  open()
  return
 if key=="inspect":
  if g.page=="" and have_marker() and row()[4]=="find" and spot.distance_to(g.hero)<data.radius:
   progress("find")
   open()
  return
 if g.page!="story":return
 if key=="back":
  g.go(back)
  return
 if key=="history":
  read_at=index()-1
  return
 if key=="current":
  read_at=-1
  return
 if key in ["prev","next"]:
  read_at=posmod(read_at+(1 if key=="next" else -1),maxi(1,index()))
  return
 if read_at>=0:return
 if ended():
  if key=="supply" and state.day<g.radio.day():
   var item=data.endings[int(state.choices["14"])]
   state.day=g.radio.day()
   g.add(item[2],int(item[3]))
   g.kit.stash_extra()
   g.store()
   g.tone(3)
  return
 var i=index()
 if key=="pause":
  state.started=false
  g.store()
  g.go("")
  return
 if key=="go":
  if g.run.horde.active():
   g.go("horde")
   return
  g.trail.state.enabled=false
  state.started=true
  if row()[4]=="fire" and not ready():
   g.base.chosen=g.base.cost.keys().find("Костёр")
   g.base.selection=-1
   g.go("base")
  elif g.place!=here(i):g.action("cmap:"+str(here(i)))
  else:g.go("")
  locate()
  g.store()
  return
 if not ready() or g.run.lv()<i+1:return
 var options=data.choices.get(str(i),[])
 if key=="claim" and options.is_empty():pass
 elif key in ["0","1"] and options.size()==2:state.choices[str(i)]=int(key)
 else:return
 var chapter=row()
 g.add(chapter[8],int(chapter[9]))
 g.life.s.xp+=xp_gain()
 state.chapter=i+1
 state.progress=0.
 locate()
 g.kit.stash_extra()
 g.store()
 g.tone(3)
func xp_gain():
 return maxi(0,(index()+1)*int(data.level_xp)-int(g.life.s.xp)) if index()<14 else 0
func hud():
 if not active() or g.run.horde.active():return false
 var ui=g.ui
 var near=have_marker() and g.hero.distance_to(spot)<data.radius
 var title=row()[6]
 if ready():title="Забрать награду"
 elif row()[4]=="fire":title="Костёр  ·  К базе"
 elif here(index())!=g.place:title="К месту задания"
 elif have_marker():
  if near and row()[4]=="find":title="Осмотреть"
  elif near:title="Связь  ·  %d с"%ceili(row()[5]-value())
  else:
   title="Маяк  ·  "+g.locator.distance(spot)
   g.run.arrow(g.hero+g.hero.direction_to(g.locator.steer(spot))*120,ui.MINT)
 elif row()[5]>1:title=("Сбор" if row()[4]=="loot" else "Победы")+"   %d / %d"%[value(),row()[5]]
 var x=g.screen.x*.5-154
 var tint=ui.AMBER if ready() or near else ui.MINT
 if g.run.danger_time()==INF and g.extra.get("guard",0)<=0:
  ui.tile(x,74,248,49,ui.GLASS,tint)
  ui.mark("radio",Vector2(x+23,98),26,tint)
  g.label(Vector2(x+45,94),"РЕЙС   %02d / 15"%(index()+1),12,tint)
  g.text_b(Vector2(x+45,114),title,15,ui.FG)
  if near and row()[4]=="find" and not g.pack.nearby() and g.promotion<=0:
   ui.button(g.screen.x*.5-106,g.screen.y-139,212,"Осмотреть","plot:inspect",true,50)
  ui.hot(x,74,248,49,"plot:inspect" if near and row()[4]=="find" else "plot:open")
 return true
func paragraph(text,x,y,w,size,tint):
 var line=""
 var font=ThemeDB.fallback_font
 for word in text.split(" "):
  var next=word if line=="" else line+" "+word
  if font.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>w:
   g.label(Vector2(x,y),line,size,tint)
   y+=size+6
   line=word
  else:line=next
 g.label(Vector2(x,y),line,size,tint)
func draw():
 var ui=g.ui
 var w=g.screen.x
 var h=g.screen.y
 var archive=read_at>=0
 var finale=ended() and not archive
 var i=read_at if archive else mini(14,index())
 var chapter=data.chapters[i]
 var ending=data.endings[int(state.choices.get("14",0))]
 var pos=round((w-960.)*.5)
 var x=pos+428
 var y=round((h-480.)*.5)
 var tone=ui.AMBER if finale or ready() else ui.MINT
 ui.heading(data.title,"Архив" if archive else "Эпилог" if finale else "Глава   %02d / 15"%(i+1))
 if index()>0:ui.button(w-273,7,174,"К сюжету" if archive else "Архив","plot:current" if archive else "plot:history",false,46)
 g.draw_texture_rect_region(art,Rect2(pos+28,y+79,378,328),Rect2(int(chapter[10])*480,0,480,420))
 ui.tile(pos+40,y+91,195,35,ui.GLASS)
 ui.mark("radio",Vector2(pos+61,y+108),21,ui.MINT)
 g.text_b(Vector2(pos+81,y+114),"Канал 17   /   "+("Эфир" if finale else chapter[1]),14,ui.FG)
 g.text_b(Vector2(pos+48,y+389),g.cfg.places[here(i)],18,ui.FG)
 for j in 15:
  ui.tile(pos+31+j*25,y+430,20,7,ui.MINT if j<index() else ui.AMBER if j==index() else ui.RIM,Color.TRANSPARENT)
 g.text_b(Vector2(x,y+108),ending[0] if finale else chapter[0],25,ui.FG)
 var note=ending[1] if finale else chapter[2].replace("{ник}",g.extra.nick if g.extra.nick else "Север").replace("{путь}",data.paths[int(state.choices.get("3",0))]).replace("{связь}",data.signal[int(state.choices.get("9",0))])
 paragraph(note,x,y+143,496,17,ui.FG)
 ui.tile(x,y+246,502,94,ui.PANEL,ui.RIM)
 var goal=chapter[6]
 var hint=chapter[7]
 if finale:
  goal="Помощь по радио"
  hint="Каждый игровой день твои друзья присылают припасы. Заглядывай сюда за грузом."
 elif archive:
  goal="Глава %d   ·   Завершена"%(i+1)
  hint="Твой выбор   ·   "+data.choices[str(i)][int(state.choices[str(i)])] if state.choices.has(str(i)) else chapter[6]
 elif ready():goal="Выполнено   ·   "+goal
 g.text_b(Vector2(x+16,y+273),goal,17,tone)
 paragraph(hint,x+16,y+299,468,15,ui.MUTED)
 if archive:
  ui.button(x,y+396,240,"‹   Раньше","plot:prev")
  ui.button(x+250,y+396,252,"Дальше   ›","plot:next")
  return
 var reward=ending[2] if finale else chapter[8]
 ui.item(reward,Vector2(x+16,y+367),29)
 g.label(Vector2(x+40,y+373),"%s × %d"%[reward,ending[3] if finale else chapter[9]],16,ui.FG)
 if not finale and xp_gain()>0:g.label(Vector2(x+336,y+373),"+%d опыта"%xp_gain(),16,ui.MINT,158)
 if finale:
  var available=state.day<g.radio.day()
  ui.button(x,y+396,194,"На вылазку","")
  ui.button(x+204,y+396,298,"Забрать груз" if available else "Получено сегодня","plot:supply" if available else "plot:back",available)
 elif ready() and data.choices.has(str(i)):
  for n in 2:ui.button(x+254*n,y+396,246,data.choices[str(i)][n],"plot:"+str(n),n==0)
 elif ready():ui.button(x,y+396,502,"Получить награду и продолжить","plot:claim",true)
 else:
  ui.button(x,y+396,166,"Отложить","plot:pause")
  ui.button(x+176,y+396,326,"К строительству" if chapter[4]=="fire" else "В путь   ›   "+g.cfg.places[here(i)],"plot:go",true)
