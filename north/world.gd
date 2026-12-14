extends Node2D
var cfg=JSON.parse_string(FileAccess.get_file_as_string("res://data.json"))
var bag={}
var hero=Vector2.ONE*cfg.size*.5
var hp=100.0
var resources=[]
var mobs=[]
var kills=0
var chain_count=0
var chain_left=0.
var clock=0.0
var cooldown=0.0
var invul=0.0
var fatal_cause=""
var page="title"
var buttons=[]
var screen=Vector2(960,480)
var origin=Vector2.ZERO
var joy=-1
var held=-1
var axis=Vector2.ZERO
var face=1
var notice=""
var until=0.0
var place=0
var view=preload("res://stage.gd").new()
var bold=preload("res://heavy.ttf")
var finger=-1
var last_drag=Vector2.ZERO
var dash=0.0
var dash_cd=0.0
var dash_period=1.9
var dash_dir=Vector2.ZERO
const GOLD=Color("ffb757")
const INK=Color("09181d")
const WHITE=Color("f1f7f4")
const PANEL=Color("183139ef")
var focus=preload("res://field_controls.gd").new()
var pick_id=-1
var pick_time=0.
var attack_period=.36
var locator=preload("res://locator.gd").new()
var routes=preload("res://routes.gd").new()
var pack=preload("res://pack.gd").new()
var ui=preload("res://ui.gd").new()
var trail=preload("res://trail.gd").new()
var story=preload("res://story.gd").new()
var kit=preload("res://kit.gd").new()
var fort=preload("res://defense.gd").new()
func max_health():return cfg.hp+5*run.s.skills[0]+6*run.s.tech[9]
var radio=preload("res://radio.gd").new()
var run=preload("res://campaign.gd").new()
var sounds=preload("res://sound.gd").new()
var audio=preload("res://audio.gd").new()
var bag_offset=0
func tone(i):
 if run.s.sound:sounds.tone(i)
func _ready():
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 add_child(sounds)
 add_child(audio)
 run.init(self)
 for i in cfg.items: bag[i]=0
 if OS.get_cmdline_user_args().has("test"):disk.path="user://test"
 else:restore()
 run.load_state()
 extra.merge({"nick":"","lens":0})
 kit.init(self)
 kit.gear.append_array(life.config.clothing.keys())
 ui.items.merge(life.config.symbols)
 fort.init(self)
 extra.merge({"smart":true,"prioritize":true,"chain":true,"dodge_help":true,"contrast":false,"details":true})
 ui.init(self)
 add_child(ui.notice_view)
 ui.notice_view.hide()
 radio.init(self)
 routes.init(self)
 locator.init(self)
 focus.init(self)
 pack.init(self)
 trail.init(self)
 story.init(self)
 view.init(self)

 farm()
func farm():
 chain_left=0.
 chain_count=0
 focus.reset()
 locator.cached=null
 resources.clear()
 mobs.clear()
 hero=Vector2.ONE*cfg.size/2
 var rng=RandomNumberGenerator.new()
 rng.seed=54+place
 for j in int(cfg.count):
  var at=Vector2(rng.randf_range(25,cfg.size-25),rng.randf_range(25,cfg.size-25))
  if at.distance_to(hero)<126:at.y-=240
  if j<5: at=hero+Vector2.RIGHT.rotated(j*1.25)*68
  resources.append({"pos":at,"id":j%5})
 run.reset()
 add("Ягоды",2*run.s.tech[4])
 for j in 15:
  spawn(hero+Vector2.RIGHT.rotated(j*2.4)*(215+j*34))
 view.set_land()
 # Reuse three patrols instead of increasing the number of animated actors.
 for i in 3:
  var e=mobs[12+i]
  var at=view.land.posts[i].move_toward(hero,190)
  at=view.land.collide(at,.45)
  e.pos=at
  e.home=at
  e.last=at
 pack.locate()
 radio.locate()
 story.locate()
 trail.locate()
func spawn(pos):
 run.spawn(pos)
func tell(t):
 notice=t
 until=Time.get_ticks_msec()+1850
func collect(o):
 if not o in resources:return
 if hero.distance_to(o.pos)>cfg.reach+12+run.s.tech[6]*15+run.s.skills[3]*5:
  tell("Подойди ближе")
  return
 view.hero.pickup=.46
 run.emit_noise(run.senses.gather[o.id])
 run.s.taken[o.key]=Time.get_unix_time_from_system()+cfg.respawn
 run.s.daily[1]+=1
 var key=cfg.items[o.id] if o.id<5 else cfg.materials[place]
 var n=3+run.s.tech[41+int(o.id)]+pack.perk(0)
 if o.id<2:
  var tool="Топор" if o.id==0 else "Кирка"
  if kit.equipped(tool):
   n+=3
   kit.wear(tool,5)
 if key=="Металлолом":n+=run.s.tech[15]
 if key=="Ягоды":radio.progress(10)
 life.s.xp+=3+pack.perk(2)
 life.s.energy=max(0,life.s.energy-2)
 add(key,n)
 tone(3)
 view.land.remove(o.key)
 resources.erase(o)
 chain_count+=1
 chain_left=6.
 var note=key+" +"+str(n)
 if chain_count==5:
  life.s.energy=minf(100.,life.s.energy+8.)
  run.practice(0)
  var bonus=5+run.benefit(0)
  life.s.xp+=bonus
  note+="    ·    +8 энергии, +%d опыта"%bonus
  chain_count=0
  chain_left=0.
  tone(3)
 elif extra.chain:note+="    ·    Серия %d / 5"%chain_count
 kit.stash_extra()
 tell(note)
 radio.s.scout+=1
 radio.progress(2)
 story.progress("loot")
 routes.add(0)
 if o.id==3:routes.add(4)
 if o.id==2:routes.add(5)
func nearest(list,point,r):
 var result=null
 for o in list:
  var d=point.distance_to(o.pos)
  if d<r:
   r=d
   result=o
 return result
func pickup_target():
 var reach=cfg.reach+12+run.s.tech[6]*15+run.s.skills[3]*5
 var tracked=locator.current()
 if extra.prioritize and tracked.begins_with("res"):
  var id=int(tracked.substr(3))
  var preferred=null
  var distance=reach*reach
  for o in resources:
   if o.id!=id:continue
   var d=hero.distance_squared_to(o.pos)
   if d<distance:
    preferred=o
    distance=d
  if preferred:return preferred
 return nearest(resources,hero,reach)
func medicine():
 var missing=max_health()-hp
 var best=""
 var score=INF
 for key in ["Аптечка","Бинт","Ягоды"]:
  if bag.get(key,0)<1:continue
  if not extra.smart:return key
  var heal=life.effects[key][2]+4*run.s.tech[14]
  var cost=heal-missing if heal>=missing else 1000.-heal
  if cost<score:
   score=cost
   best=key
 return best
func gather():
 var o=pickup_target()
 if o: collect(o)
 else: tell("Подойди к дереву, камню или ящику")
func attack():
 if cooldown>0:return
 run.attack()
func tick(dt):
 clock+=dt
 chain_left=maxf(0.,chain_left-dt)
 if chain_left<=0:chain_count=0
 extra.guard=maxf(0,extra.get("guard",0.)-dt)
 life.tick(self,dt)
 cooldown-=dt
 invul-=dt
 if axis.x!=0:face=sign(axis.x)
 dash_cd-=dt
 dash-=dt
 if dash>0:hero+=dash_dir*dt*389
 hero=(hero+axis.rotated(-view.heading)*dt*cfg.speed*(1+run.s.tech[3]*0.06+(.18 if pack.model()==2 else 0)+pack.perk(5))*(.65 if run.slow>0 else 1)*(1 if life.s.energy>0 else 0.55)).clamp(Vector2.ONE*15,Vector2.ONE*(cfg.size-15))
 hero=view.land.collide(hero).clamp(Vector2.ONE*15,Vector2.ONE*(cfg.size-15))
 focus.advance(dt)
 if pick_id>=0:
  pick_time-=dt
  if pick_time<=0:
   pick_time=cfg.focus.pick_interval
   var nearby=pickup_target()
   if nearby:collect(nearby)
 if held>=0:attack()
 routes.sector()
 run.tick(dt)
 locator.tick()
 story.tick(dt)
 if hp<=0:
  run.death()
  go("dead")
  store()
var mastery_origin="skills"
var origin_book="hub"
func go(s):
 if s=="" and extra.has("defeat"):s="dead"
 if s=="legal":ui.show_legal(0)
 elif ui.notice_view.is_inside_tree():ui.notice_view.hide()
 if s=="styles" or page=="styles":
  routes.cursor=routes.s.paint
  routes.pending=-1
  view.change_outfit()
 if radio.s!=null:radio.update_time()
 if s!=page:base.reset_tools()
 if s=="mastery":mastery_origin=page if page in ["skills","tasks"] else "skills"
 if s=="base":
  base.pointer=-1
  base.choosing=false
  base.hover=-1
  if base.selection>=0:base.wing=base.selection>=200
 if s=="settings":ui.aids=false
 if s=="map":radio.map_tab=place/8
 if s=="local":until=0.
 if s=="pets":pack.open()
 if s=="shelter":view.visit()
 ui.input.visible=s=="profile"
 if s=="profile":
  ui.input.text=extra.nick
  ui.profile_note=""
 if s=="craft" and s!=page:
  life.from_stock=false
  life.show_station(self,0)
 if s!="craft":life.from_stock=false
 if s=="bag":
  kit.discard=false
  kit.assign=false
  kit.stash_extra()
 if s!=page:
  if s in ["book","profile","map","hub","styles"]:until=0.0
  view.spin=0.
  view.turned=false
 if s=="book" and s!=page:
  origin_book="map" if page=="map" else "hub"
  ui.book_page=0
  ui.zone=run.z()
  ui.entry=0
 page=s
 pick_id=-1
 focus.cancel()
 finger=-1
 joy=-1
 held=-1
 axis=Vector2.ZERO
 buttons.clear()
func action(k):
 tone(0)
 if k.begins_with("slot:"):
  ui.slot=clampi(int(k.substr(5)),0,2)
  return
 if k.begins_with("bind:"):
  ui.bind_key(k.substr(5))
  return
 if k.begins_with("project:"):
  run.project_claim(int(k.substr(8)))
  return
 if k.begins_with("trail:"):
  trail.action(k.substr(6))
  return
 if k.begins_with("plot:"):
  story.action(k.substr(5))
  return
 if k=="unlock":
  focus.target=null
  return
 if k=="palette" and page=="settings":
  extra.palette=(ui.palette+1)%3
  ui.apply_palette()
  store()
  return
 if k=="aids":
  ui.aids=not ui.aids
  return
 if k.begins_with("opt:"):
  var key=k.substr(4)
  if key=="sound":run.s.sound=not run.s.sound
  elif key in ["hold_pick","steady","lock_on","numbers","big_notice","smart","prioritize","chain","dodge_help","contrast","details"]:extra[key]=not extra[key]
  if not extra.lock_on:focus.target=null
  if extra.steady:view.kick=0.
  store()
  return
 if k.begins_with("track:"):
  locator.select(k.substr(6))
  return
 if k.begins_with("legal:"):
  ui.show_legal(int(k.get_slice(":",1)))
  return
 if k.begins_with("style:"):
  routes.act(k.substr(6))
  return
 if k=="atlas_more":
  ui.book_page+=1
  return
 if k.begins_with("dog:"):
  pack.command(k.substr(4))
  return
 if k.begins_with("work:"):
  life.command(self,k.substr(5))
  return
 if k.begins_with("kit:"):
  kit.act(k.substr(4))
  return
 if k.begins_with("bossview:"):
  var id=int(k.get_slice(":",1))
  go("book")
  ui.zone=id/2 if id<10 else id-10
  ui.entry=10+id%2 if id<10 else 17
  return
 if k.begins_with("atlas:"):
  view.spin=0.
  view.turned=false
  var v=int(k.substr(6))
  if v<0:
   ui.zone=-v-1
   ui.book_page=0
  else:ui.entry=v
  return
 match k:
  "rotate_left","rotate_right":
   view.turned=true
   view.spin+=PI*.25 if k=="rotate_right" else -PI*.25
   return
  "fortify":
   fort.upgrade()
   return
  "start":
   var value=ui.input.text.strip_edges()
   if value.length()<2:
    ui.profile_note="Введите минимум два символа"
    return
   var fresh=extra.nick=="" and kills==0
   if fresh:
    for item in ["Вода","Ягоды","Бинт"]:add(item,2)
    add("Искра",1)
    add("Заряды",35)
    kit.s.gun=4
   extra.nick=value
   ui.input.release_focus()
   store()
   if fresh:story.open()
   else:go("")
   return
  "lens":
   extra.lens=(int(extra.lens)+1)%4
   view.change_outfit()
   return
  "look":
   run.s.look=(int(run.s.look)+1)%4
   view.change_outfit()
   store()
   return
  "inspect":
   if view.home.near>=0:
    base.selection=view.home.near
    go("base")
    base.act(self,"use")
   return
  "camera":
   view.tactical=not view.tactical
   return
  "dash":
   var emergency=life.s.energy<12 and run.danger_time()<INF
   if dash_cd<=0 and (life.s.energy>=12 or emergency):
    dash_dir=(axis.rotated(-view.heading) if axis.length()>.1 else run.evade(-view.aim)).normalized()
    run.emit_noise(run.senses.dash)
    focus.begin_dash()
    dash=.21
    dash_period=(1.9-.16*run.s.tech[10])*(2. if emergency else 1.)
    dash_cd=dash_period
    if nearest(mobs,hero,119):radio.progress(13)
    invul=.28
    life.s.energy=maxf(0.,life.s.energy-12)
   return
  "pouch":
   bag_offset=0 if bag_offset else 30
   return
  "learn":
   run.s.step=0
   go("")
   return
  "density":
   extra.compact=not ui.minimal()
   store()
   return
  "quality":
   extra.quality=(int(extra.quality)+1)%3
   view.quality()
   store()
   return
  "sound":
   run.s.sound=not run.s.sound
   store()
   return
  "all_tracks":
   if page=="pass":radio.claim_all()
   return
  "claim":
   run.rewards()
   return
  "nextpass":
   run.pass_tab=(run.pass_tab+1)%5
   return
 if k.begins_with("c") and ":" in k:
  run.act(k.substr(1))
  return
 if k=="quick":
  if hp>=max_health():return tell("Здоровье уже полное")
  var remedy=medicine()
  if remedy.is_empty():return tell("Нет лекарств и ягод")
  life.consume(self,remedy)
  return
 if k.begins_with("b:"):
  base.act(self,k.substr(2))
  return
 if k.begins_with("use:"):
  life.consume(self,k.substr(4))
  return
 if k.begins_with("make:"):
  life.craft(self,int(k.substr(5)))
  return
 match k:
  "more":tab=(tab+1)%3
  "new":
   if page!="dead":return
   extra.erase("defeat")
   extra.guard=cfg.recovery.shield
   fatal_cause=""
   life.s.energy=100
   run.slow=0.
   invul=0.
   dash=0.
   dash_cd=0.
   cooldown=0.
   life.s.food=100
   life.s.water=100
   life.s.rad=0
   life.s.temperature=0
   hp=max_health()
   farm()
   var bed=base.find(self,int(extra.get("bed",-1)))
   if bed and bed.hp>0 and bed.name=="Кровать":
    go("shelter")
    view.home.wake(self)
    view.focus=Vector3(view.home.pos.x,0,view.home.pos.y)
   else:go("")
   store()
  "take":gather()
  _:go(k)
func touch(id,at,down):
 if not down:
  focus.release(id,at)
  if pick_id==id:pick_id=-1
  if page=="base" and base.pointer==id:
   base.pointer=-1
   if base.hover>=0:base.put(self,base.grid(at))
   base.hover=-1
  if joy==id:
   axis=Vector2.ZERO
   joy=-1
  if held==id:held=-1
  if finger==id:finger=-1
  return
 for pair in buttons:
  if pair[0].has_point(at):
   ui.pressed(pair[1])
   if pair[1]=="take" and extra.hold_pick and page=="":
    pick_id=id
    pick_time=cfg.focus.pick_interval
    gather()
   elif pair[1]=="attack":
    held=id
    attack()
   else:action(pair[1])
   return
 if page=="local":
  locator.pin(at)
  return
 if page=="base" and base.pointer==-1:
  base.hover=base.grid(at)
  if base.hover>=0:base.pointer=id
 if (page in ["book","pets"] and at.x<screen.x*.49) or (page in ["profile","styles"] and at.x>420):
  finger=id
  last_drag=at
  return
 if not page in ["","shelter"]:return
 if focus.press(id,at):
  finger=id
  last_drag=at
  return
 if at.x<screen.x*.46 and at.y>screen.y*.43:
  joy=id
  origin=at
  return
 var obj=nearest(resources,view.target(at),25)
 if page=="" and obj and hero.distance_to(obj.pos)<90:collect(obj)
 else:
  finger=id
  last_drag=at
func _input(e):
 if e is InputEventScreenDrag and finger==e.index:
  if focus.tap_id==e.index:
   if e.position.distance_to(focus.start)<cfg.focus.tap_slop:return
   focus.cancel()
  var delta=e.position-last_drag
  if page in ["profile","book","pets","styles"]:
   view.spin+=delta.x*.014
   view.turned=true
   last_drag=e.position
   return
  view.heading-=delta.x*.006
  view.tilt=clamp(view.tilt+delta.y*.004,.27,1.13)
  last_drag=e.position
 if e is InputEventScreenTouch:touch(e.index,e.position,e.pressed)
 if e is InputEventScreenDrag and page=="base" and base.pointer==e.index:base.hover=base.grid(e.position)
 if e is InputEventScreenDrag and joy==e.index:axis=((e.position-origin)/52).limit_length()
var seen_level=0
var promotion=0.0
func _process(dt):
 if seen_level!=run.lv():
  if seen_level>0 and run.lv()>seen_level:promotion=3.2
  seen_level=run.lv()
 if page=="" and Time.get_ticks_msec()>=until:promotion=maxf(0,promotion-dt)
 radio.update_time()
 screen=get_viewport_rect().size
 life.finish(self)
 autosave+=dt
 if autosave>=30:
  store()
  autosave=0
 
 if page=="":tick(min(dt,.06))
 view.update(min(dt,.06))
 audio.tick(self,dt)
 queue_redraw()
func rect(pos,size,col):
 draw_rect(Rect2(pos,size),col)
func label(pos,t,n=18,col=WHITE,w=-1):
 draw_string(ThemeDB.fallback_font,pos,str(t),HORIZONTAL_ALIGNMENT_CENTER if w>0 else HORIZONTAL_ALIGNMENT_LEFT,w,n,col)
func btn(x,y,w,t,k,active=false,h=54):
 ui.button(x,y,w,t,k,active,h)
func _draw():
 buttons.clear()
 var w=screen.x
 var h=screen.y
 if page in ["title","profile"]:
  home_screen(w,h)
  return
 if page=="shelter":
  ui.tile(20,12,216,50,ui.GLASS)
  ui.mark("base",Vector2(46,37),25,ui.MINT)
  label(Vector2(68,43),"Убежище  ·  %d/300"%extra.blocks.size(),16,WHITE)
  ui.button(247,12,132,"Штаб","estate",false,50)
  ui.tile(w-182,12,162,50,ui.GLASS)
  for j in 3:
   var x=w-182+j*54
   ui.mark(["camera","hammer","exit"][j],Vector2(x+27,37),26,WHITE if j!=1 else GOLD)
   ui.hot(x,12,54,50,["camera","base",""][j])
  if radio.present():btn(30,86,230,"Марта  •  "+radio.eta(),"vendor",true,46)
  if view.home.near>=0:btn(w-220,h-97,182,extra.blocks[str(view.home.near)].name,"inspect",true,68)
  joystick(h)
  toast(w,h)
  return
 if page=="":
  view.hud()
  pack.field_ui()
  game_hud(w,h)
  focus.draw()
  if extra.get("guard",0)>0:
   ui.tile(w*.5-88,70,176,35,ui.GLASS,ui.MINT)
   ui.mark("shield",Vector2(w*.5-66,87),21,ui.MINT)
   label(Vector2(w*.5-47,93),"Защита  ·  %d с"%ceili(extra.guard),16,ui.MINT)
  if not pack.nearby() and promotion>0 and Time.get_ticks_msec()>=until:
   ui.tile(w*.5-132,h-137,264,49,INK,GOLD)
   ui.mark("lab",Vector2(w*.5-105,h-113),27,GOLD)
   label(Vector2(w*.5-80,h-107),"Ур. %d  •  Технологии"%seen_level,17,GOLD)
   ui.hot(w*.5-132,h-137,264,49,"lab")
 else:
  if page=="styles":routes.draw()
  elif page=="pets":pack.draw()
  elif page=="book":ui.book()
  else:
   ui.backdrop(w,h)
  if page=="dead":
   ui.recovery(w,h)
  else:
   ui.iconbtn(w-84,7,"close",parent_page(),false,51,46)
   if page=="shortcuts":
    ui.shortcut_page()
    return
   if page=="trail":
    trail.draw()
    toast(w,h)
    return
   if page=="story":
    story.draw()
    return
   if page=="garden":
    base.farm_panel(self)
    toast(w,h)
    return
   if page=="estate":
    base.estate(self)
    toast(w,h)
    return
   if page in ["base","chest"]:base.draw(self)
   if page=="bag":ui.bag()
   if page=="armory":ui.armory()
   if page=="shield":fort.draw()
   if page=="legal":ui.legal()
   if page=="hub":ui.hub()
   if page not in ["bag","base","chest","craft","book","armory","shield","hub","pets","styles","legal"]:run.menu()
   if page=="craft":workshop()
 toast(w,h)
func toast(w,h):
 if Time.get_ticks_msec()>=until:return
 var n=21 if extra.big_notice else 17
 var span=minf(w-556,454) if page=="" else 452
 while n>12 and ThemeDB.fallback_font.get_string_size(notice,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>span-24:n-=1
 var y=h-108 if page in ["","shelter"] else 10
 if page=="book":y=334
 ui.tile((w-span)*.5,y,span,39,INK,Color("ba8734"))
 label(Vector2(0,y+26),notice,n,GOLD,w)
var disk=preload("res://save.gd").new()
var life=preload("res://survival.gd").new()
var tab=0
var autosave=0.0
var base=preload("res://base.gd").new()
var extra={"blocks":{}}
func add(key,n):
 bag[key]=bag.get(key,0)+n
func store():
 if not disk.write({"version":1,"bag":bag,"stats":life.s,"kills":kills,"hp":max(hp,1),"place":place,"extra":extra}):tell("Ошибка сохранения")
func restore():
 var saved=disk.read()
 if saved.is_empty():return
 bag.merge(saved.bag,true)
 life.s.merge(saved.stats,true)
 kills=int(saved.kills)
 hp=saved.hp
 place=int(saved.place)
 extra.merge(saved.extra,true)
func _exit_tree():
 focus.reset()
 focus.g=null
 trail.g=null
 story.g=null
 locator.g=null
 ui.g=null
 routes.g=null
 pack.g=null
 kit.g=null
 fort.g=null
 radio.g=null
 run.g=null
var quitting=false
func _notification(what):
 if not is_node_ready() or quitting:return
 if what==NOTIFICATION_APPLICATION_PAUSED:
  radio.update_time()
  store()
  if page=="":go("hub")
  else:go(page)
  radio.last_ms=Time.get_ticks_msec()
  audio.music.stream_paused=true
  audio.feet.stop()
  sounds.stop()
 elif what==NOTIFICATION_APPLICATION_RESUMED:
  radio.last_ms=Time.get_ticks_msec()
  audio.music.stream_paused=false
 elif what==NOTIFICATION_WM_GO_BACK_REQUEST:
  store()
  if page=="title":
   quitting=true
   set_process(false)
   set_process_input(false)
   audio.music.stop()
   audio.feet.stop()
   sounds.stop()
   await get_tree().create_timer(.24).timeout
   get_tree().quit()
  else:go(parent_page())
func parent_page():
 match page:
  "","dead","profile","legal":return "title"
  "shortcuts":return "settings"
  "trail":return trail.back
  "story":return story.back
  "estate":return "base"
  "garden":return "estate"
  "mastery":return mastery_origin
  "projects":return "tasks"
  "local":return "map"
  "book":return origin_book
  "chest","shelter":return "base"
  "hub","bag","base":return ""
 return "hub"
func workshop():life.draw(self)
func text_b(at,t,n,col):
 draw_string(bold,at,t,HORIZONTAL_ALIGNMENT_LEFT,-1,n,col)
func home_screen(w,h):
 var x=round(w*.068)
 var y=round(h*.5)
 var a=Color(ui.INK,.99)
 var b=Color(ui.INK,0.)
 rect(Vector2.ZERO,Vector2(w*.21,h),a)
 draw_polygon(PackedVector2Array([Vector2(w*.21,0),Vector2(w*.65,0),Vector2(w*.53,h),Vector2(w*.21,h)]),PackedColorArray([a,b,b,a]))
 if not extra.contrast:
  var edge=Color(Color.WHITE,.43)
  var clear=Color(Color.WHITE,0.)
  draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(w*.57,0),Vector2(w*.57,h),Vector2(0,h)]),PackedColorArray([edge,clear,clear,edge]),PackedVector2Array([Vector2.ZERO,Vector2(.78,0),Vector2(.78,1),Vector2(0,1)]),ui.FOREST)
 if page=="profile":
  ui.profile()
  return
 ui.mark("Компас",Vector2(x+19,y-181),46,ui.MINT)
 text_b(Vector2(x+51,y-175),"ПОЛЯРНАЯ ЗОНА",15,ui.MINT)
 ui.tile(x+217,y-198,84,32,ui.GLASS,ui.RIM)
 label(Vector2(x+217,y-176),str(ProjectSettings.get_setting("application/config/version")),16,WHITE,84)
 rect(Vector2(x,y-155),Vector2(330,1),Color(ui.MINT,.31))
 text_b(Vector2(x-1,y-87),"МЁРТВЫЙ",67,Color.BLACK)
 text_b(Vector2(x-4,y-6),"СЕВЕР",98,Color.BLACK)
 text_b(Vector2(x-3,y-91),"МЁРТВЫЙ",67,WHITE)
 text_b(Vector2(x-6,y-10),"СЕВЕР",98,ui.AMBER)
 if ui.palette==0:
  for dy in [-114,-46]:rect(Vector2(x, y+dy),Vector2(324,1),Color(ui.INK,.52))
 if disk.recovered_from!="":label(Vector2(x,y+5),"Восстановлено из резервной копии",14,ui.MINT)
 ui.tile(x,y+14,336,71,ui.GLASS,ui.RIM)
 ui.rank_ring(Vector2(x+35,y+49))
 ui.meter(x+70,y+76,246,3,1. if run.lv()>=50 else fmod(life.s.xp,120.)/120.,ui.MINT)
 var name=extra.nick if extra.nick else "Новый выживший"
 var n=18
 while n>12 and bold.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>258:n-=1
 text_b(Vector2(x+70,y+44),name,n,WHITE)
 label(Vector2(x+70,y+67),cfg.places[place]+"   ·   День "+str(radio.day()),14,ui.MUTED)
 btn(x,y+98,336,"Возродиться" if extra.has("defeat") else "Продолжить" if extra.nick else "Начать игру","profile" if extra.nick=="" else "",true,60)
 btn(x,y+168,190,"Персонаж","profile",false,48)
 btn(x+200,y+168,136,"Об игре","legal",false,48)
func game_hud(w,h):
 ui.hud(w,h)
func joystick(h):
 var j=origin if joy>=0 else Vector2(124,h-103)
 var active=joy>=0
 draw_circle(j,58,Color(ui.INK,.52 if active else .34),true,-1,true)
 draw_arc(j,58,0,TAU,64,Color("ffffff65"),1.5,true)
 if axis.length()>.1:draw_arc(j,58,axis.angle()-.45,axis.angle()+.45,14,ui.MINT,3,true)
 draw_circle(j+axis*40,22,Color("e7f4f5ce" if active else "eff8f7a6"),true,-1,true)
