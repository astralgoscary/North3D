extends RefCounted
var g
var kit
var glyphs=JSON.parse_string(FileAccess.get_file_as_string("res://glyphs.json"))
var atlas=preload("res://glyphs.svg")
var enamel=preload("res://enamel.svg")
var regions={}
var names=["Карта","Убежище","Рюкзак","Верстак","Нефть","Технологии","Спутники","Навыки","Задания","Рынок","Бестиарий","Пропуски","Эфир","Арсенал","Оборона","Персонаж"]
var links=["map","base","bag","craft","oil","lab","pets","skills","tasks","trade","book","pass","radio","armory","shield","profile"]
var items={"Ягоды":"food","Паёк":"food","Вода":"water","Морс":"water","Фляга":"water","Антирад":"lab","Аптечка":"quick","Бинт":"roll","Ткань":"roll","Кожа":"coat","Дерево":"wood","Доски":"wood","Топор":"craft","Кирка":"hammer","Камень":"metal","Корм":"pets","Топливо":"oil","Нефть":"oil","Аккумулятор":"bolt","Компас":"map","Амулет":"star","Термос":"water","Детали":"gear","Рюкзак":"bag","Сапоги":"boot","Провода":"bolt","Заряды":"bolt","Радио":"radio","Шлем":"helm","Броня":"coat","Монеты":"coin","Плата":"chip","Электроника":"chip","Железо":"metal","Металлолом":"metal","Кислота":"lab","Фонарь":"eye"}
const FG=Color("fcfaf0")
var MINT=Color("76f5cb")
var AMBER=Color("ffb757")
var MUTED=Color("b5cfce")
var BLUE=Color("98dafe")
var INK=Color("09181d")
var PANEL=Color("183139")
const FAINT=Color("bde9dd28")
const RED=Color("ff795f")
var GLASS=Color("07191eee")
var RIM=Color("92cfc958")
var input=LineEdit.new()
var stencil=preload("res://field_marks.svg")
var field_ids={}
var palette=0
const THEMES=["Лагерь","Лагуна","Иней"]
func apply_palette():
 palette=clampi(int(g.extra.get("palette",0)),0,2)
 var colors=[
  ["c7dd94","f7b656","cbd4cd","abcfd8","0c1518","273236","101a1eea","b7c7b16b"],
  ["76f5cb","ffb757","b5cfce","98dafe","09181d","183139","07191eee","92cfc958"],
  ["92dfff","ffab83","bccce0","bcb9ff","101728","233249","101b2cf2","a3c0ed62"]
 ][palette]
 MINT=Color(colors[0])
 AMBER=Color(colors[1])
 MUTED=Color(colors[2])
 BLUE=Color(colors[3])
 INK=Color(colors[4])
 PANEL=Color(colors[5])
 GLASS=Color(colors[6])
 RIM=Color(colors[7])
 skins.clear()
 for mode in ["normal","focus"]:
  var frame=input.get_theme_stylebox(mode)
  frame.bg_color=PANEL
  frame.border_color=AMBER if mode=="focus" else RIM
 input.add_theme_color_override("caret_color",AMBER)
 input.add_theme_color_override("font_placeholder_color",MUTED)
var zone=0
var entry=0
var book_page=0
var profile_note=""
const GEAR=preload("res://supplies.png")
const FOREST=preload("res://taiga.png")
const SCENES=preload("res://expeditions.svg")
const REAL=["map","base","bag","craft","oil","lab","pets","skills","tasks","trade","book","pass","radio","box","shield","helm","quick","coat","Ягоды","water","Корм","roll","food","Фляга","wood","Камень","Доски","Топливо","Провода","gear","boot","coin","Металлолом","chip","Компас","Фонарь"]
const TOOLS=preload("res://workbench.png")
const MATERIALS=["Топор","Кирка","Верёвка","Уголь","Железо","Сталь","Кожа","Ткань","Стекло","Пластик","Кислота","Аккумулятор","Морс","Семена","Рагу","Травяной чай","Термос","Сыворотка","Антирад","Хладогель","Термокуртка","Защитный костюм","Экзокаркас","Амулет","Кувалда","toolbox","reserve","metal","scope","blueprints","gun","long","plasma","Заряды","horde","binoculars"]
const ALIAS={"Искра":"gun","Пульс":"plasma","Шквал":"long","Гром":"long","Север":"long","Метель":"long","Аврора":"gun","Орбита":"plasma","Зенит":"plasma","hammer":"Кувалда","guide":"blueprints","camera":"binoculars","tune":"toolbox","armory":"box","profile":"helm","Нефть":"oil","Плата":"chip","Электроника":"chip","Бинт":"roll","Паёк":"food","Вода":"water","Аптечка":"quick","Дерево":"wood","Монеты":"coin","Шлем":"helm","Рюкзак":"bag","Сапоги":"boot","Броня":"coat","Радио":"radio","Детали":"gear"}
var photos={}
func photo(k,p,sz):
 var src=photos[k]
 var tex=TOOLS if ALIAS.get(k,k) in MATERIALS else GEAR
 var size=src.size*(sz/maxf(src.size.x,src.size.y))
 var target=Rect2((p-size*.5).round(),size.round())
 g.draw_texture_rect_region(tex,Rect2(target.position+Vector2(0,2),target.size),src,Color("00000092"))
 g.draw_texture_rect_region(tex,target,src)
func vista(i,dest,crop=0,alpha=1.):
 g.draw_texture_rect_region(SCENES,dest,Rect2(i%7*320+crop+1,i/7*104+1,318-crop,102),Color(Color.WHITE,alpha))
func init(game):
 for i in REAL.size():
  var row=i/6
  var ys=[0,211,424,638,843,1047,1254]
  var xs=[0,209,419,628,837,1049,1254]
  var col=i%6
  photos[REAL[i]]=Rect2(xs[col]+2,ys[row]+2,xs[col+1]-xs[col]-4,ys[row+1]-ys[row]-4)
 for i in MATERIALS.size():photos[MATERIALS[i]]=Rect2(i%6*209+1,i/6*209+1,207,207)
 for k in ALIAS:photos[k]=photos[ALIAS[k]]
 g=game
 kit=g.kit
 for i in glyphs.size():regions[glyphs[i]]=Rect2((i%8)*96,(i/8)*96,96,96)
 g.add_child(input)
 input.max_length=16
 input.placeholder_text="Введите никнейм"
 input.position=Vector2(49,119)
 input.size=Vector2(359,56)
 input.add_theme_font_size_override("font_size",21)
 input.add_theme_color_override("font_color",FG)
 input.add_theme_color_override("caret_color",AMBER)
 input.add_theme_color_override("font_placeholder_color",MUTED)
 for state in ["normal","focus"]:
  var frame=StyleBoxFlat.new()
  frame.bg_color=PANEL
  frame.border_color=AMBER if state=="focus" else RIM
  frame.set_border_width_all(2 if state=="focus" else 1)
  frame.content_margin_left=13
  frame.content_margin_right=13
  frame.set_corner_radius_all(4)
  input.add_theme_stylebox_override(state,frame)
 var symbols=glyphs.slice(0,20)+["shield","box","check","Компас"]
 for i in symbols.size():field_ids[symbols[i]]=Rect2((i%8)*96,(i/8)*96,96,96)
 apply_palette()
 input.text_submitted.connect(func(_t):input.release_focus())
 input.hide()
func mark(k,p,size=30,color=FG):
 if size>=22 and photos.has(k) and not g.extra.contrast:
  photo(k,p,size)
  return
 var bright=color==FG or color==accent() or color==AMBER or color==MINT or color==BLUE
 var src=regions.get(k,regions.box)
 var target=Rect2((p-Vector2.ONE*size*.5).round(),Vector2.ONE*roundf(size))
 if palette==0 and field_ids.has(k):
  g.draw_texture_rect_region(stencil,target,field_ids[k],color)
  return
 if palette==0 and bright and k in ["tune","gear","badge","armory","exit","sound","muted","sort","star","hammer","clock","coin","bolt","next","prev","vital"]:
  g.draw_texture_rect_region(atlas,target,src,color)
  return
 g.draw_texture_rect_region(enamel if bright else atlas,target,src,Color.WHITE if bright else color)
# A short, local response keeps taps visible when an action stays on this page.
var pressed_key=null
var pressed_page=""
var pressed_at=0
func pressed(k):
 pressed_key=k
 pressed_page=g.page
 pressed_at=Time.get_ticks_msec()
func reaction(k):
 if k!=pressed_key or pressed_page!=g.page:return 0.
 return maxf(0.,1.-(Time.get_ticks_msec()-pressed_at)/170.)
var ridges=preload("res://horizons.svg")
var skins={}
var chart=preload("res://isobars.svg")
var aids=false
func category():
 if g.page in ["estate","garden","base","craft","shield","oil","chest","horde","shelter"]:return 1
 if g.page in ["skills","armory","pets","profile","styles"]:return 2
 if g.page in ["lab","book","trade","pass","vendor","settings","legal"]:return 3
 return 0
func accent():
 return [MINT,AMBER,BLUE,Color("e2d09a") if palette==0 else Color("ffb1b5")][category()]
func backdrop(w,h):
 var tint=accent()
 var a=INK.lerp(tint,.16)
 var b=INK.darkened(.49)
 g.draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(w,0),Vector2(w,h),Vector2(0,h)]),PackedColorArray([a,b,b,PANEL.darkened(.17)]))
 if not g.extra.contrast:
  g.draw_texture_rect(FOREST,Rect2(0,0,w,h),false,Color(Color.WHITE,.76 if g.page=="hub" else .44))
 g.rect(Vector2(0,0),Vector2(w,60),Color(INK,.96))
 g.rect(Vector2(0,60),Vector2(w,1),Color(tint,.26))
 g.rect(Vector2(0,15),Vector2(4,30),tint)
 for i in 3:g.rect(Vector2(28+i*12,59),Vector2(8,3),Color(tint,1.-i*.23))
func tile(x,y,w,h,col,outline=FAINT):
 if w<=0 or h<=0:return
 var radius=mini(6 if palette==0 else 10,int(minf(w,h)*.17))
 if palette==0 and col.b>col.r and col.v<.58:col=Color(PANEL.lerp(INK,clampf(1.-col.v*3.,0.,1.)),col.a)
 elif col.b>col.g+.04 and col.v<.5:col=Color(col.r*.86,col.g*1.14,col.b*.87,col.a)
 if g.extra.get("contrast",false) and col.a>.69 and col.v<.57:
  col=Color(col.darkened(.37),1.)
  if outline.a>.06:outline=Color(outline,.6)
 var key=Vector3i(col.to_rgba32(),outline.to_rgba32(),radius)
 var style=skins.get(key)
 if style==null:
  style=StyleBoxFlat.new()
  style.bg_color=col
  style.set_corner_radius_all(radius)
  style.corner_detail=1 if palette==0 else 4
  style.border_color=outline
  if outline.a>0 and h>8:style.set_border_width_all(1)
  if skins.size()<240:skins[key]=style
 g.draw_style_box(style,Rect2(x,y,w,h))
func hot(x,y,w,h,k):
 g.buttons.append([Rect2(x,y,w,h),k])
func surface(x,y,w,h,on,bg):
 var tint=accent()
 var base=PANEL.lerp(tint,.065).lerp(bg,.12)
 if h>=42:tile(x,y+2,w,h,Color("03091385"),Color.TRANSPARENT)
 tile(x,y,w,h,AMBER if on else base,Color("ffda90") if on else Color(tint,.34))
 if w>32 and h>=38:
  g.rect(Vector2(x+7,y+1),Vector2(w-14,1),Color(Color.WHITE,.42 if on else .14))
  g.rect(Vector2(x+7,y+h-3),Vector2(w-14,2),Color(Color.BLACK,.22))
  if on and w>110:
   for j in 3:
    var pt=Vector2(x+w-24+5*j,y+h-5)
    g.draw_line(pt,pt+Vector2(5,-9),Color(INK,.25),2,true)
func iconbtn(x,y,id,k,on=false,w=54,h=54):
 var press=reaction(k)
 var close=id=="close"
 if close:
  var center=Vector2(x+w*.5,y+h*.5)
  g.draw_circle(center,21,PANEL.lerp(accent(),press*.36),true,-1,true)
  g.draw_circle(center,21,Color(accent(),.4),false,1.25,true)
 else:surface(x,y,w,h,on,Color("202d46").lerp(accent(),press*.44))
 mark(id,Vector2(x+w*.5,y+h*.5),min(24 if close else 28,h-12)-press*3,INK if on else FG)
 hot(x,y,w,h,k)
func heading(title,sub=""):
 var id={"mastery":"badge","garden":"Ягоды","trail":"pets","story":"radio","estate":"base","projects":"gear","legal":"info","craft":"craft","bag":"bag","map":"map","shield":"shield","armory":"armory","horde":"horde","settings":"tune"}.get(g.page,g.page if g.page in glyphs else "Компас")
 g.draw_circle(Vector2(45,31),21,Color(accent(),.12),true,-1,true)
 mark(id,Vector2(45,31),29,accent())
 g.text_b(Vector2(70,40),title,23,FG)
 var end=70+g.bold.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x
 g.label(Vector2(end+22,38),sub,16,MUTED)
func item_id(k):
 if regions.has(k):return k
 var i=kit.weapon(k)
 if i>=0:return kit.weapon_icon(i)
 return items.get(k,"box")
func color(k):
 var i=kit.weapon(k)
 if i>=0:return Color(kit.weapons[i][8])
 if k in ["Компас","Амулет","Термос","Монеты"]:return AMBER
 return [FG,AMBER,BLUE,MINT,Color("ddbb95")][kit.family(k)]
func item(k,p,sz):
 mark(k if photos.has(k) and not g.extra.contrast else item_id(k),p,sz,FG)
const SIGN={
 "mastery":"badge","garden":"Ягоды","b:restock":"box","b:farmplan":"hammer","aids":"tune","work:stock":"box","trail:open":"pets","trail:go":"pets","trail:search":"pets","plot:open":"radio","plot:go":"map","plot:claim":"badge","plot:history":"book","estate":"base","all_tracks":"badge","projects":"gear","kit:labready":"check","kit:labindex":"hub","lab":"lab","tasks":"tasks","skills":"skills","radio":"radio","hub":"check","":"resume","new":"rotate","start":"check","learn":"guide","craft":"craft","armory":"armory","bag":"bag","shelter":"base","shield":"shield","horde":"horde",
 "legal":"info","trade":"trade","vendor":"vendor","pass":"pass","map":"map","base":"hammer","claim":"star","profile":"helm","look":"coat","lens":"eye","title":"undo",
 "kit:consume":"quick","kit:equip":"coat","kit:assign":"stack","kit:fix":"craft","kit:reserve":"box","kit:discard":"bin","kit:split":"split","kit:scroll":"next",
 "dog:roster":"pets","dog:atlas":"book","dog:den":"base","dog:travel":"map","dog:tame":"pets","dog:take":"pets","dog:train":"skills","dog:breed":"pets","dog:build":"hammer",
 "b:fuel":"oil","b:rotate":"rotate","b:remove":"bin","b:fix":"craft","work:mode:1":"gear","work:mode:2":"clock","fortify":"shield","style:apply":"check",
 "legal:0":"shield","legal:1":"info","legal:2":"guide","density":"eye","quality":"tune","styles":"star","work:next":"next"
}
func button(x,y,w,t,k,on=false,h=54):
 var press=reaction(k)
 var danger=k=="kit:discard" or k=="b:remove"
 var tint=Color("213946").lerp(Color("36636b"),press)
 surface(x,y,w,h,on,tint)
 if on:
  tile(x+3,y+h-5,w-6,3,Color("cd7021"),Color.TRANSPARENT)
  tile(x+4,y+1,w-8,2,Color("ffdf9a"),Color.TRANSPARENT)
 var col=INK if on else Color("ffc1b3") if danger else FG
 var id=SIGN.get(k,"")
 if k.begins_with("work:station:"):id=["craft","fire","metal","lab","armory","bolt"][int(k.get_slice(":",2))]
 if k.begins_with("ctrack:"):id="pass"
 if k.begins_with("work:") and on and not id:id="craft"
 if t in ["‹","›","<",">"]:
  mark("prev" if t in ["‹","<"] else "next",Vector2(x+w*.5,y+h*.5),28-press*4,col)
  hot(x,y,w,h,k)
  return
 var font=ThemeDB.fallback_font
 var n=17
 var length=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
 while n>12 and length>w-13:
  n-=1
  length=font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x
 var offset=0
 if id and length+42<=w:
  offset=29
  mark(id,Vector2(x+(w-length-offset)*.5+11,y+h*.5),23-press*3,col if on or danger else accent())
 g.label(Vector2(x+offset,y+h*.5+n*.34+press),t,n,col,w-offset)
 hot(x,y,w,h,k)
func ui_store_link():
 var x=g.screen.x-304
 button(x,7,207,"Облики   ·   %d"%g.routes.s.coins,"styles",false,46)
 mark("coin",Vector2(x-103,30),24,AMBER)
 g.label(Vector2(x-84,36),str(int(g.bag.get("Монеты",0))),16,FG)
func rank_ring(p):
 var fraction=1. if g.run.lv()>=50 else fmod(g.life.s.xp,120.)/120.
 g.draw_circle(p,20,INK,true,-1,true)
 g.draw_arc(p,20,0,TAU,44,Color("3b5663"),2.5,true)
 if fraction>.001:g.draw_arc(p,20,-PI/2,-PI/2+fraction*TAU,48,AMBER,2.5,true)
 g.label(Vector2(p.x-22,p.y+6),str(g.run.lv()),17,AMBER,44)
func awards():
 var state=g.run.s
 var count=0
 for i in 3:
  count+=maxi(0,mini(50,int([g.life.s.xp,state.scout,state.signals][i]/g.cfg.tracks[i][2]))-int(state.prizes[i]))
 return count
func task_count():
 var s=g.run.s
 var count=int(s.quest<13 and g.run.conditions()[int(s.quest)])
 for i in 3:
  if not i in s.orders and s.daily[i]>=[10,5,1][i]:count+=1
 return count
func hub():
 var w=g.screen.x
 var h=g.screen.y
 var s=g.run.s
 rank_ring(Vector2(51,30))
 var nick=g.extra.nick if g.extra.nick!="" else "Север"
 var n=22
 while n>12 and g.bold.get_string_size(nick,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>w-713:n-=1
 g.text_b(Vector2(87,30+n*.35),nick,n,FG)
 var label="Сюжет  ·  %02d / 15"%(g.story.index()+1) if not g.story.ended() else "Сюжет  ·  Финал"
 button(w-618,7,187,label,"plot:open",g.story.ready() or (g.story.ended() and g.story.state.day<g.radio.day()),46)
 ui_store_link()
 var bw=(w-96.)/4
 var step=(h-184.)*.25
 var order=[0,2,8,12,1,3,4,14,15,7,6,13,5,10,9,11]
 var tasks=task_count()
 var rewards=awards()
 var upgrades=lab_available().size()
 var points=g.run.lv()-1-s.skills.reduce(func(a,b):return a+b)
 var hints=["Локаций   %d"%g.cfg.places.size(),g.fort.stages[g.fort.s.level],"Места   %d / %d"%[kit.used(),kit.capacity()],"В очереди   %d"%g.life.s.queue.size(),"Качалки   %d / 5"%s.pumps.size(),"Доступно   %d"%upgrades,"В отряде   %d"%g.pack.owned(),"Ранги   +%d"%g.run.available_ranks() if g.run.available_ranks()>0 else "Очки   %d"%points,"Награды   %d"%tasks if tasks else "Путь   %d / 13"%s.quest,"Марта на базе" if g.radio.present() else "Марта   "+g.radio.eta(),"Боссы   %d / 15"%s.wins.size(),"Награды   %d"%rewards if rewards else "Три сезона",g.radio.fmt(s.mission.end-s.time) if g.radio.active() else "События","Заряды   %d"%g.bag.get("Заряды",0),"Рейд   "+g.radio.fmt(g.fort.remaining()),"Уровень   %d"%g.run.lv()]
 var flags=[not g.locator.grave().is_empty(),false,not kit.s.reserve.is_empty(),false,false,upgrades>0,false,points>0 or g.run.available_ranks()>0,tasks>0,g.radio.present(),false,rewards>0,g.radio.active(),false,g.fort.remaining()<g.cfg.day,false]
 for col in 4:
  var left=30+col*(bw+12)
  var tint=[MINT,AMBER,BLUE,Color("e2d09a") if palette==0 else Color("ffb1b5")][col]
  g.rect(Vector2(left,66),Vector2(bw,24),Color(INK,.87))
  g.rect(Vector2(left,66),Vector2(4,24),tint)
  g.text_b(Vector2(left+12,84),["ВЫЛАЗКА","УБЕЖИЩЕ","ВЫЖИВШИЙ","МИР"][col],15,tint)
  for row in 4:
   var j=order[col*4+row]
   var id=links[j]
   var y=95+row*step
   var cy=y+(step-6)*.5
   var press=reaction(id)
   g.rect(Vector2(left,y),Vector2(bw,step-6),Color(INK,.98))
   if not g.extra.contrast:vista(j,Rect2(left,y,bw,step-6),0,.29+press*.3)
   g.draw_rect(Rect2(left,y,bw,step-6),Color(tint,.34),false,1)
   mark("helm" if id=="profile" else id,Vector2(left+bw-38,cy),minf(step-14,60)-press*5,FG)
   g.text_b(Vector2(left+12,cy-2),names[j],18,FG)
   g.label(Vector2(left+12,cy+19),hints[j],14,AMBER if flags[j] else MUTED)
   if flags[j]:g.rect(Vector2(left,y+10),Vector2(3,step-26),AMBER)
   hot(left,y,bw,step-6,id)
 var y=h-80
 button(30,y,178,"Продолжить","",true,58)
 button(218,y,113,"Орда","horde",false,58)
 var gap=(w-960)*.5
 button(341,y,158+gap,"Интерфейс · "+("Мини" if minimal() else "Весь"),"density",false,58)
 button(509+gap,y,180+gap,"Графика · "+["Эко","Баланс","Ультра"][g.extra.quality],"quality",false,58)
 iconbtn(w-261,y,"tune","settings",false,95,58)
 iconbtn(w-156,y,"sound" if s.sound else "muted","sound",false,58,58)
 iconbtn(w-88,y,"exit","title",false,58,58)
func settings():
 var w=g.screen.x
 heading("Настройки","Помощь" if aids else "Управление")
 button(w-502,7,183,"Тема  ·  "+THEMES[palette],"palette",false,46)
 button(w-308,7,203,"Управление" if aids else "Помощь в игре","aids",aids,46)
 var bw=(w-76)/2
 var labels=["Сбор удержанием","Приоритет цели","Спокойная камера","Показывать урон","Крупные подсказки","Музыка и звуки"]
 var hints=["Удерживай ладонь для сбора рядом","Коснись врага, чтобы выбрать его","Без тряски и покачивания камеры","Числа и искры при попадании","Увеличить текст уведомлений","Все звуки игры"]
 var keys=["hold_pick","lock_on","steady","numbers","big_notice","sound"]
 var icons=["take","attack","camera","bolt","eye","sound"]
 if aids:
  keys=["smart","prioritize","chain","dodge_help","contrast","details"]
  icons=["quick","map","wood","dash","eye","clock"]
  labels=["Быстрое лечение","Целевой сбор","Серия сбора","Точный рывок","Высокий контраст","Подсказки кнопок"]
  hints=["Выбирать лечение по размеру раны","Сначала собирать отмеченный ресурс","Показывать серию и время до сброса","Подсвечивать момент уклонения","Затемнить панели и выделить рамки","Показывать лечение и время рывка"]
 for i in 6:
  var x=30+(i%2)*(bw+16)
  var y=79+(i/2)*98
  var key=keys[i]
  var on=g.run.s.sound if key=="sound" else g.extra[key]
  tile(x,y,bw,87,PANEL,Color(MINT,.34) if on else FAINT)
  g.draw_circle(Vector2(x+31,y+30),20,Color(MINT if on else MUTED,.11),true,-1,true)
  mark(icons[i],Vector2(x+31,y+33),29,accent())
  g.text_b(Vector2(x+57,y+35),labels[i],18,FG)
  g.label(Vector2(x+21,y+67),hints[i],15,MUTED)
  tile(x+bw-74,y+16,55,28,MINT if on else INK,MINT if on else MUTED)
  g.draw_circle(Vector2(x+bw-(33 if on else 60),y+30),10,INK if on else FG,true,-1,true)
  if on:mark("check",Vector2(x+bw-58,y+30),16,INK)
  hot(x,y,bw,87,"opt:"+key)
 button(30,390,bw*.5-5,"Обучение","learn")
 button(35+bw*.5,390,bw*.5-5,"Быстрые кнопки","shortcuts")
 button(46+bw,390,bw,"Готово","hub",true)
func minimal():
 return g.extra.get("compact",true)
func bag():
 kit.rows()
 var w=g.screen.x
 var panel=w-383
 heading("Рюкзак","%d / %d    •    %d монет"%[kit.used(),kit.capacity(),g.bag.get("Монеты",0)])
 meter(29,57,panel-34,4,kit.used()/float(kit.capacity()),AMBER if kit.used()>=kit.capacity() else MINT)
 var tw=(panel-28)/7.0
 for j in 7:
  iconbtn(28+tw*j,67,["hub","armory","coat","quick","metal","reserve","sort"][j],"kit:filter:"+str(j) if j<6 else "kit:sort",kit.category==j if j<6 else kit.ordered,tw-6,45)
 var dx=(panel-28)/6.0
 for j in 30:
  var x=28+(j%6)*dx
  var y=121+(j/6)*57
  var i=kit.offset+j
  var filled=i<kit.stacks.size()
  var chosen=filled and kit.selected_stack==i
  tile(x,y,dx-6,52,PANEL.lerp(AMBER,.22) if chosen else PANEL if filled else INK,AMBER if chosen else RIM if filled else FAINT)
  if chosen:
   g.rect(Vector2(x,y),Vector2(16,3),AMBER)
   g.rect(Vector2(x+dx-22,y+49),Vector2(16,3),AMBER)
  if filled:
   var pair=kit.stacks[i]
   var hue=color(pair[0])
   g.draw_circle(Vector2(x+dx*.42,y+25),21,Color(hue,.09),true,-1,true)
   tile(x+7,y+46,dx-44,2,hue,Color.TRANSPARENT)
   item(pair[0],Vector2(x+dx*.42,y+25),44)
   if kit.equipped(pair[0]) and kit.category!=5:mark("check",Vector2(x+dx-19,y+12),16,MINT)
   tile(x+dx-38,y+29,30,21,Color("04090ce8"),Color.TRANSPARENT)
   g.label(Vector2(x+dx-39,y+45),str(pair[1]),15,FG,31)
   hot(x,y,dx-6,52,"kit:slot:"+str(i))
 var f=["Все","Оружие","Экипировка","Расходники","Материалы","Резерв"][kit.category]
 g.label(Vector2(31,441),f+"    •    "+str(kit.stacks.size()),17,MUTED)
 if kit.stacks.size()>30:button(panel-140,413,132,"Ещё   >","kit:scroll",false,44)
 button(panel-282,413,133,"Верстак","craft",false,44)
 var x=panel+9
 var key=kit.selected
 tile(x,67,346,391,PANEL)
 if key=="":
  mark("bag",Vector2(x+173,192),66,MUTED)
  g.label(Vector2(x,263),"Здесь пока пусто",18,FG,346)
  button(x+33,355,280,"На вылазку","",true)
  return
 tile(x+14,81,70,70,GLASS,Color(color(key),.5))
 item(key,Vector2(x+49,116),57)
 var size=21
 while size>13 and g.bold.get_string_size(key,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>239:size-=1
 g.text_b(Vector2(x+94,118),key,size,FG)
 g.label(Vector2(x+94,144),"%d шт."%kit.stacks[kit.selected_stack][1],15,MUTED)
 if kit.category==5:
  g.label(Vector2(x+18,201),"Излишки хранятся в резерве.",17)
  button(x+16,380,314,"В рюкзак","kit:reserve",true)
  return
 var desc=kit.desc(key)
 for j in 3:g.label(Vector2(x+18,182+j*25),desc[j],17,MINT if j==0 else FG)
 if kit.assign:
  g.label(Vector2(x+16,283),"Выбери быструю ячейку",18)
  for j in 4:
   button(x+16+j*80,310,72,str(j+1),"kit:belt:"+str(j),true)
   item(kit.s.belt[j],Vector2(x+52+j*80,404),34)
  return
 if key in g.life.effects:
  button(x+16,252,150,"Применить","kit:consume",true)
  button(x+175,252,155,"На пояс","kit:assign")
 elif key in kit.gear or kit.weapon(key)>=0:
  button(x+16,252,150,"Снять" if kit.equipped(key) else "Надеть","kit:equip",true)
  if kit.s.wear.get(key,0)>0:button(x+175,252,155,"Ремонт • 3 дет.","kit:fix")
 elif key=="Заряды":button(x+16,252,314,"Арсенал","armory",true)
 else:button(x+16,252,314,"К верстаку","craft",true)
 button(x+16,316,150,"Соединить" if kit.s.cuts.has(key) else "Разделить","kit:split")
 button(x+175,316,155,"В резерв","kit:reserve")
 button(x+16,380,314,"Точно убрать 1 шт.?" if kit.discard else "Выбросить 1 шт.","kit:discard",kit.discard)
func armory():
 heading("Арсенал   %d / 2"%(kit.forge_tab+1),"Детали %d   /   Заряды %d"%[g.bag.get("Детали",0),g.bag.get("Заряды",0)])
 var w=(g.screen.x-76)/2
 var start=kit.forge_tab*10
 for i in range(start,mini(start+10,kit.weapons.size())):
  var a=kit.weapons[i]
  var x=32+(i%2)*(w+10)
  var y=73+((i-start)/2)*66
  var active=kit.s.gun==i
  tile(x,y,w,60,Color("383b31") if active else PANEL,AMBER if active else FAINT)
  g.rect(Vector2(x+w-104,y+11),Vector2(1,38),FAINT)
  if active:g.rect(Vector2(x+1,y+10),Vector2(4,40),AMBER)
  item(a[0],Vector2(x+31,y+30),45)
  g.text_b(Vector2(x+60,y+24),a[0],17,FG)
  g.label(Vector2(x+155,y+23),a[10] if i>=10 else a[1],13,MUTED)
  g.label(Vector2(x+60,y+46),"%d урона  •  %.2f с  •  %s"%[kit.weapon_power(i),kit.weapon_interval(i),a[7]],14,color(a[0]))
  var owned=g.bag.get(a[0],0)>0
  var locked=not owned and g.run.lv()<kit.weapon_level(i)
  var ready=owned or (not locked and g.bag.get("Детали",0)>=a[6])
  g.label(Vector2(x+w-102,y+36),("В руках" if active else "Взять") if owned else ("Ур. %d"%kit.weapon_level(i) if locked else "%d дет."%a[6]),16,MINT if active else AMBER if ready else MUTED,100)
  hot(x,y,w,60,"kit:armory:"+str(i))
 if start:
  g.label(Vector2(38,370),"Ближний бой — два верхних ряда. Для дальних атак нужны заряды.",16,MUTED)
  g.label(Vector2(g.screen.x-182,370),"Уровень %d"%g.run.lv(),16,MINT)
 button(32,411,301,"Заряды ×%d за 3 детали"%kit.ammo_bundle(),"kit:ammo",true,48)
 button(553,411,g.screen.x-585,"‹   Базовая серия" if start else "Полярная серия   ›","kit:forgepage",false,48)
 button(347,411,192,"Открыть рюкзак","bag",false,48)
func profile():
 tile(24,18,408,432,GLASS,RIM)
 g.rect(Vector2(24,18),Vector2(6,58),MINT)
 for j in 4:g.rect(Vector2(335+j*17,47),Vector2(11,11),AMBER if j==g.run.s.look else RIM)
 var x=48
 mark("helm",Vector2(x+17,52),39,AMBER)
 g.text_b(Vector2(x+48,64),"Выживший",30,FG)
 g.label(Vector2(x,101),"Позывной   /   до 16 символов",16,MUTED)
 button(x,193,357,"Облик    /    "+["Следопыт","Странник","Полярник","Фантом"][int(g.run.s.look)]+"    >","look")
 button(x,260,357,"Цвет глаз    /    "+["Лёд","Солнце","Мята","Вишня"][int(g.extra.lens)]+"    >","lens")
 g.label(Vector2(x,343),profile_note if profile_note else "Проведи по герою, чтобы повернуть",16,AMBER if profile_note else MUTED)
 button(x,367,239,"Сохранить и играть","start",true,60)
 button(x+249,367,107,"Назад","title",false,60)
func meter(x,y,w,h,fraction,tint):
 g.rect(Vector2(x,y),Vector2(w,h),Color("ffffff2b"))
 if fraction>0:g.rect(Vector2(x,y),Vector2(w*minf(fraction,1),h),tint)
func detailed():
 return not minimal() or minf(g.life.s.food,minf(g.life.s.water,g.life.s.energy))<=25
func vitals():
 var s=g.life.s
 var hp=float(g.hp)/g.max_health()
 var critical=hp<=.25
 var pulse=.5+.5*sin(g.clock*6)
 var full=detailed()
 tile(20,12,298,90 if full else 60,GLASS,Color(RED,.45+.54*pulse) if critical else RIM)
 hot(20,12,298,90 if full else 60,"density")
 rank_ring(Vector2(50,42))
 var site=g.cfg.places[g.place]
 var size=16
 while size>12 and g.bold.get_string_size(site,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>197:size-=1
 g.text_b(Vector2(85,36),site,size,FG)
 mark("vital",Vector2(295,30),22,RED if critical else MINT)
 meter(85,46,146,10,hp,RED if critical else AMBER if hp<.5 else MINT)
 for i in 3:g.rect(Vector2(121+i*36,46),Vector2(2,10),Color(INK,.68))
 if not g.extra.contrast:
  g.draw_arc(Vector2(50,42),24,-PI*.5,-PI*.5+TAU*hp,56,RED if critical else MINT,2,true)
 g.label(Vector2(236,56),"%d/%d"%[ceili(g.hp),int(g.max_health())],14,RED if critical else FG,79)
 for j in (3 if full else 0):
  var x=32+j*96
  var value=[s.food,s.water,s.energy][j]
  var tint=RED if value<=25 else [MINT,BLUE,AMBER][j]
  mark(["food","water","bolt"][j],Vector2(x+10,82),22,tint)
  g.label(Vector2(x+23,87),str(ceili(value)),15,tint if value<=25 else FG)
  meter(x+55,80,25,4,value/100.,tint)
 if s.rad>0:
  var tint=RED if s.rad>=80 else AMBER
  tile(255,109,49,50,GLASS,tint)
  var center=Vector2(279,125)
  g.draw_circle(center,2,tint)
  for i in 3:g.draw_arc(center,7,i*TAU/3,i*TAU/3+PI/3,8,tint,6,true)
  g.label(Vector2(255,153),"%d%%"%mini(100,ceili(s.rad)),14,tint,49)
 if absf(s.temperature)>1:
  var degree=absf(s.temperature)
  var c=RED if degree>=g.life.config.critical else BLUE if s.temperature<0 else AMBER
  tile(20,232,203,36,GLASS)
  mark("snow" if s.temperature<0 else "fire",Vector2(40,250),23,c)
  g.label(Vector2(57,255),("Холод " if s.temperature<0 else "Жара ")+"%d%%"%degree,14,c)
  meter(153,247,57,5,degree/100.,c)
func action_pad(p,r,key,lit=false,dim=false):
 var primary=key=="attack"
 var press=1. if lit and primary else reaction(key)
 var radius=r*(.84 if minimal() else .93)-press*3.
 var fg=INK if primary else MUTED if dim else MINT if lit else FG
 var bg=AMBER if primary else GLASS.lerp(PANEL,press)
 if palette==0:
  bg=Color(INK,.76) if primary else Color(INK,.68)
  fg=AMBER if primary and lit else FG if primary else fg
 g.draw_circle(p+Vector2(0,2),radius+1,Color("02111b45"),true,-1,true)
 g.draw_circle(p,radius,bg,true,-1,true)
 var rim=AMBER if primary else MINT if lit else Color("dfedff58")
 g.draw_arc(p,radius-1,0,TAU,56,rim,2.4 if lit else 1.3,true)
 if primary:
  for j in 4:
   var a=j*PI*.5
   g.draw_arc(p,radius+4,a-.27,a+.27,12,AMBER,2,true)
 mark(key,p,radius*(1.16 if palette==0 else .99),fg)
 var progress=0.
 if key=="take" and g.pick_id>=0:progress=g.pick_time/g.cfg.focus.pick_interval
 if key=="dash":progress=g.dash_cd/g.dash_period
 if primary:progress=g.cooldown/maxf(.01,g.attack_period)
 if progress>0:g.draw_arc(p,radius-4,-PI/2,-PI/2+TAU*minf(1.,progress),48,AMBER if palette==0 or not primary else Color("95431a"),3,true)
 hot(p.x-r,p.y-r,2*r,2*r,key)
func belt(w,h):
 var visible=[]
 for i in 4:
  if not minimal() or g.bag.get(kit.s.belt[i],0)>0:visible.append(i)
 var start=(w-64*visible.size())*.5
 if visible.size():tile(start,h-64,64*visible.size(),50,GLASS,RIM)
 for j in visible.size():
  var i=visible[j]
  var key=kit.s.belt[i]
  var x=start+j*64
  var count=int(g.bag.get(key,0))
  if j:g.rect(Vector2(x,h-50),Vector2(1,22),FAINT)
  mark(item_id(key),Vector2(x+19,h-39),27-3*reaction("kit:field:"+str(i)),FG if count else MUTED)
  g.label(Vector2(x+32,h-33),str(count) if count<1000 else "999+",15 if count<100 else 12,MINT if count else MUTED,31)
  hot(x,h-64,64,50,"kit:field:"+str(i))
func hud(w,h):
 vitals()
 var nav=navigation()
 var start=w-20-54*nav.size()
 tile(start,12,54*nav.size(),50,GLASS,RIM)
 for i in nav.size():
  var x=start+i*54
  if i:g.rect(Vector2(x,26),Vector2(1,22),FAINT)
  var selected=nav[i]=="camera" and g.view.tactical
  mark(nav[i],Vector2(x+27,37),28-3*reaction(nav[i]),AMBER if nav[i]=="hub" else MINT if selected else FG)
  hot(x,12,54,50,nav[i])
 var remedy=g.medicine()
 var heal=not remedy.is_empty() and g.hp<g.max_health()
 action_pad(Vector2(w-99,h-94),59,"attack",g.held>=0)
 var pickup=g.pickup_target()
 action_pad(Vector2(w-218,h-73),42,"take",pickup!=null)
 action_pad(Vector2(w-191,h-167),40,"dash",g.dash>0,g.life.s.energy<12 and g.run.danger_time()==INF)
 action_pad(Vector2(w-83,h-211),38,"quick",heal and g.hp<g.max_health()*.5,not heal)
 if g.extra.details:
  if heal:
   var value=ceili(minf(g.max_health()-g.hp,g.life.effects[remedy][2]+4*g.run.s.tech[14]))
   tile(w-113,h-193,60,23,INK,FAINT)
   mark(item_id(remedy),Vector2(w-101,h-182),17,FG)
   g.label(Vector2(w-92,h-176),"+%d"%value,14,MINT)
  if g.dash_cd>0:
   tile(w-214,h-148,46,22,INK,FAINT)
   g.label(Vector2(w-214,h-132),"%.1f"%g.dash_cd,14,AMBER,46)
  if pickup:
   var id=pickup.id
   item(g.cfg.items[id] if id<5 else g.cfg.materials[g.place],Vector2(w-240,h-98),21)
 if g.extra.dodge_help and g.dash_cd<=0 and g.run.danger_time()<=g.focus.info.perfect_window:
  g.draw_arc(Vector2(w-191,h-167),38,0,TAU,48,MINT,4,true)
 if g.extra.chain and g.chain_count>0:
  var cx=w-218
  for j in 5:g.draw_circle(Vector2(cx-26+j*13,h-36),4,MINT if j<g.chain_count else INK,true,-1,true)
  meter(cx-31,h-27,62,3,g.chain_left/6.,MINT)
 belt(w,h)
 var a=kit.s.gun
 var name=kit.weapons[a][0] if a>=0 else "Импульс"
 var charges=int(g.bag.get("Заряды",0))
 var low=a>=0 and charges<kit.weapons[a][5]
 var y=110 if detailed() else 80
 var compact=minimal()
 var width=86 if compact else 222
 tile(20,y,width,46,GLASS)
 mark(item_id(name) if a>=0 else "bolt",Vector2(43,y+23),24,AMBER)
 if not compact:g.label(Vector2(66,y+29),name,15,FG)
 g.label(Vector2(20+width-56,y+29),str(charges) if charges<10000 else "9999+",15,RED if low else FG,53)
 hot(20,y,width,46,"kit:switch")
 g.run.radar()
 hot(w-156,75,120,120,"map")
 g.run.coach()
 g.radio.hud()
 g.joystick(h)
func book():
 var w=g.screen.x
 var h=g.screen.y
 var c=g.cfg
 for j in 2:
  var left=18 if j==0 else w*.49-58
  tile(left,h*.5-25,44,54,Color("102029bc"))
  g.label(Vector2(left,h*.5+10),"‹" if j==0 else "›",30,FG,44)
  hot(left,h*.5-25,44,54,"rotate_left" if j==0 else "rotate_right")
 var big=g.life.is_boss(entry)
 var n=g.life.book_kind(zone,entry)
 var special=big and n>=10
 var x=w*.49
 tile(x,72,w-x-30,305,Color("101c34f5"))
 g.rect(Vector2(24,11),Vector2(w-124,47),Color("101c34fa"))
 for i in 5:
  button(23+i*(w-125)/5.0,11,(w-125)/5.0-4,c.areas[i],"atlas:"+str(-i-1),zone==i,47)
 var name=c.bosses[n] if big else c.strains[zone]+" "+c.mobs[n][0].to_lower()
 g.text_b(Vector2(x+23,113),name,24,AMBER if big else FG)
 var category="ОСОБЫЙ БОСС" if special else "БОСС" if big else "ЗАРАЖЁННЫЙ"
 var life=c.boss_hp+n*90 if big else c.mobs[n][1]*(1+.3*zone)
 g.label(Vector2(x+24,148),category+"   •   Здоровье %d   •   Урон %d"%[life,18 if big else c.mobs[n][3]+zone],16,MINT)
 g.label(Vector2(x+24,179),(c.moves[n] if big else c.traits[n])+"  •  "+c.effect[zone],16)
 g.rect(Vector2(x+24,196),Vector2(w-x-80,1),FAINT)
 var line="Локации    /    нажми для перехода"
 var sites=range(c.places.size()).filter(func(i):return int(c.zone[i])==zone)
 if special:
  sites=[int(c.lairs[zone])]
  line="Сначала победи двух боссов этого биома"
  if zone*2+1 in g.run.s.wins:line="Доступен  •  следуй по красной стрелке"
 elif big:line="После %d побед"%c.goal[n%2]+(" и первого босса" if n%2 else "")
 if big and n in g.run.s.wins:line="Победа одержана"
 g.label(Vector2(x+24,224),line,16,AMBER)
 book_page=posmod(book_page,maxi(1,ceili(sites.size()/4.)))
 if sites.size()>4:button(w-158,200,115,"Ещё  %d/%d"%[book_page+1,ceili(sites.size()/4.)],"atlas_more",false,40)
 if special:
  button(x+21,245,w-x-72,c.places[sites[0]]+"   ›","cmap:"+str(sites[0]),true,53)
  g.label(Vector2(x+24,332),"Награда   •   40 монет и 4 топлива",16,MINT)
 else:
  for j in mini(4,sites.size()-book_page*4):
   var i=sites[book_page*4+j]
   button(x+21+(j%2)*(w-x-63)/2,244+(j/2)*54,(w-x-76)/2,c.places[i],"cmap:"+str(i),i==g.place,49)
 var order=[0,1,2,3,4,5,6,7,8,9,12,13,14,15,16,10,11,17]
 var bw=(w-36)/float(order.size())
 for j in order.size():
  var i=order[j]
  var left=18+j*bw
  var top=h-79
  var boss=g.life.is_boss(i)
  var won=boss and g.life.book_kind(zone,i) in g.run.s.wins
  var ink=INK if i==entry else MINT if won else AMBER if boss else FG
  tile(left+2,top,bw-4,60,AMBER if entry==i else INK)
  mark("check" if won else "star" if boss else "book",Vector2(left+bw*.5,top+19),22,ink)
  g.label(Vector2(left,top+50),("Б%d"%(j-14) if boss else "%02d"%(j+1)),14,ink,bw)
  hot(left,top,bw,60,"atlas:"+str(i))
const LAB_GROUPS=["Основы","Выживание","Заражённые","Мутации и арсенал","Арсенал и биомы","Добыча и спутники","Спутники и база","Радиособытия","Полярная серия","Полевые системы"]
const LAB_ICONS=["gear","vital","book","armory","map","wood","shield","radio","snow","chip"]
const LAB_SYMBOLS=[
 ["gear","coat","bolt","dash","Ягоды","oil","eye","chip"],
 ["water","shield","dash","bolt","pets","lab","quick","gear"],
 ["marker","dash","attack","Защитный костюм","eye","muted","radio","shield"],
 ["vital","fire"],[],
 ["fire","wood","Камень","Ягоды","water","Ткань","map","pets"],
 ["pets","pets","pets","attack","marker","base","shield","base"],
 ["radio","Компас","marker","eye","quick","box","stack","chip"],
 [],
 ["Сталь","coat","bolt","armory","eye","star","vital","muted"]
]
func lab_symbol(i):
 if i>=26 and i<36:return kit.weapons[i-26][0]
 if i>=64 and i<72:return kit.weapons[i-54][0]
 if i>=36 and i<40:return ["wood","water","metal","snow"][i-36]
 return LAB_SYMBOLS[i/8][i%8]
func lab_ready(i):
 var rank=int(g.run.s.tech[i])
 return rank<5 and g.run.lv()>=g.run.need(i,rank) and g.bag.get("Детали",0)>=6*(rank+1) and g.bag.get("Топливо",0)>=rank
func lab_available():
 var choices=[]
 for i in g.cfg.tech.size():
  if lab_ready(i):choices.append(i)
 return choices
func lab_directory(choices,width,top,span):
 for i in LAB_GROUPS.size():
  var x=32+(i%2)*(width+10)
  var y=top+i/2*span
  var total=0
  var ready=0
  for k in range(i*8,i*8+8):
   total+=int(g.run.s.tech[k])
   if k in choices:ready+=1
  var tint=MINT if ready else MUTED
  tile(x,y,width,span-6,PANEL,accent() if kit.lab_tab==i else FAINT)
  mark(LAB_ICONS[i],Vector2(x+28,y+(span-6)*.5),29,accent())
  g.text_b(Vector2(x+55,y+26),LAB_GROUPS[i],17,FG)
  g.label(Vector2(x+54,y+47),"%d / 40"%total,14,MUTED)
  meter(x+122,y+38,width-270,6,total/40.,accent())
  g.label(Vector2(x+width-137,y+35),"Готово" if total==40 else "Доступно  %d"%ready,15,tint,108)
  mark("next",Vector2(x+width-18,y+30),19,MUTED)
  hot(x,y,width,span-6,"kit:labgroup:"+str(i))
func research():
 var w=g.screen.x
 var r=g.run
 var lv=r.lv()
 var xp=int(g.life.s.xp)%120
 var t=kit.lab_tab
 var choices=lab_available()
 var width=(w-74)/2.
 var footer=g.screen.y-76
 var top=72.
 var space=footer-top-8
 mark("lab",Vector2(47,31),30,accent())
 g.text_b(Vector2(72,40),"Технологии",23,FG)
 g.label(Vector2(267,31),"Ур. %d    %d / 120 опыта"%[lv,xp] if lv<50 else "Ур. 50    Максимум",14,MINT)
 meter(267,39,173,5,xp/120. if lv<50 else 1.,MINT)
 var total=0
 for rank in r.s.tech:total+=int(rank)
 g.label(Vector2(w-478,31),"Ранги   %d / 400"%total,14,accent())
 meter(w-478,39,123,5,total/400.,accent())
 for k in 2:
  var name=["Детали","Топливо"][k]
  item(name,Vector2(w-304+114*k,32),26)
  g.label(Vector2(w-283+114*k,39),str(int(g.bag.get(name,0))),18,FG)
 var filtered=kit.lab_mode==1
 var directory=kit.lab_mode==2
 var pages=maxi(1,ceili(choices.size()/8.)) if filtered else LAB_GROUPS.size()
 kit.lab_page=clampi(kit.lab_page,0,pages-1)
 var page=kit.lab_page if filtered else t
 if directory:
  lab_directory(choices,width,top,space/5.)
 elif filtered and choices.is_empty():
  var complete=total>=400
  var cy=top+space*.5
  mark("check" if complete else "lab",Vector2(w*.5,cy-65),48,MINT if complete else accent())
  g.label(Vector2(0,cy-4),"Все технологии изучены" if complete else "Пока нет доступных улучшений",22,FG,w)
  g.label(Vector2(0,cy+30),"Собрано 400 рангов" if complete else "Проверь уровень, запас деталей и топлива",16,MUTED,w)
  button(w*.5-125,cy+56,250,"Все разделы","kit:labindex")
 else:
  var span=space/4.
  for j in 8:
   var slot=page*8+j
   if filtered and slot>=choices.size():break
   var i=choices[slot] if filtered else slot
   var rank=int(r.s.tech[i])
   var need=r.need(i,rank)
   var locked=lv<need and rank<5
   var ready=i in choices
   var x=32+(j%2)*(width+10)
   var y=top+(j/2)*span
   var cy=y+(span-7)*.5
   tile(x,y,width,span-7,GLASS if locked else PANEL,Color(MINT,.55) if ready else FAINT)
   mark(lab_symbol(i),Vector2(x+29,cy),30,MUTED if locked else MINT if ready else accent())
   g.text_b(Vector2(x+54,cy-7),g.cfg.tech[i],17,MUTED if locked else FG)
   g.label(Vector2(x+54,cy+19),g.cfg.buff[i].replace("HP","здоровья"),14,MUTED)
   var sx=x+width-113
   for q in 5:tile(sx+q*20,cy-18,17,6,MINT if q<rank else FAINT,Color.TRANSPARENT)
   if locked or rank==5:
    g.label(Vector2(sx-3,cy+19),"Ур. %d"%need if locked else "Изучено",14,MUTED if locked else MINT,103)
   else:
    for k in 2:
     var key=["Детали","Топливо"][k]
     var cost=[6*(rank+1),rank][k]
     var px=sx+10+55*k
     var tint=RED if g.bag.get(key,0)<cost else MINT if ready else FG
     mark(item_id(key),Vector2(px,cy+13),19,tint)
     g.label(Vector2(px+13,cy+19),str(cost),15,tint)
   hot(x,y,width,span-7,"clab:"+str(i))
 button(32,footer,160,"К списку" if directory else "Разделы","kit:labindex",directory)
 button(202,footer,201,"Доступно   %d"%choices.size(),"kit:labready",filtered)
 if directory:
  g.label(Vector2(417,footer+34),"Выбери раздел для перехода",17,MUTED,w-449)
 elif pages>1:
  button(418,footer,64,"‹","kit:labtab:-1")
  button(w-96,footer,64,"›","kit:labtab:1")
  var title="Улучшения" if filtered else LAB_GROUPS[t]
  g.label(Vector2(482,footer+34),"%d / %d    %s"%[page+1,pages,title],17,FG,w-578)
 else:button(418,footer,w-450,"Показать все технологии","kit:labready")
var notice_view=RichTextLabel.new()
var legal_tab=0
func show_legal(index):
 legal_tab=index
 if notice_view.text.is_empty():
  notice_view.position=Vector2(38,146)
  notice_view.add_theme_font_size_override("normal_font_size",17)
  notice_view.add_theme_constant_override("line_separation",4)
  notice_view.add_theme_color_override("default_color",FG)
  notice_view.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  notice_view.scroll_active=true
  notice_view.mouse_filter=Control.MOUSE_FILTER_STOP
 notice_view.size=g.screen-Vector2(76,169)
 notice_view.text=FileAccess.get_file_as_string("res://"+["privacy.txt","Godot-license.txt","font-license.txt"][index])
 if index==2:notice_view.text+="\n"+FileAccess.get_file_as_string("res://Apache-2.0.txt")
 notice_view.scroll_to_line(0)
 notice_view.show()
func legal():
 heading("Об игре","Мёртвый Север 3D    /    "+str(ProjectSettings.get_setting("application/config/version")))
 var width=(g.screen.x-60)/3.
 for i in 3:
  button(30+i*width,76,width-8,["Конфиденциальность","Godot и библиотеки","Шрифты"][i],"legal:"+str(i),legal_tab==i,48)
 notice_view.size=g.screen-Vector2(76,169)

func recovery(w,h):
 var report=g.extra.get("defeat",{"reason":"Заражённые","place":g.place,"lost":{}})
 var x=w*.5-368
 var y=h*.5-188
 var grave=g.run.s.grave
 var left=maxf(0.,grave.get("until",0.)-Time.get_unix_time_from_system())
 var lost=report.lost
 mark("vital",Vector2(x+19,y+30),35,RED)
 g.text_b(Vector2(x+49,y+40),"Вылазка прервана",27,FG)
 g.label(Vector2(x+446,y+38),g.cfg.places[int(report.place)],17,MUTED,290)
 tile(x,y+63,736,215,PANEL)
 g.text_b(Vector2(x+24,y+101),"Причина  ·  "+report.reason,19,FG)
 var tip="Снаряжение осталось при тебе"
 if not lost.is_empty():
  tip="Белая стрелка ведёт к вещам  ·  "+g.radio.fmt(left) if left>0 else "Время на возврат вещей истекло"
 g.label(Vector2(x+24,y+136),tip,17,AMBER if left>0 else MUTED)
 if lost.is_empty():
  mark("check",Vector2(x+47,y+206),32,MINT)
  g.label(Vector2(x+77,y+212),"В этой вылазке ты ничего не потерял",19,MINT)
 var i=0
 for k in lost:
  var px=x+24+i*116
  tile(px,y+157,108,90,INK)
  item(k,Vector2(px+31,y+186),30)
  g.label(Vector2(px+48,y+192),str(int(lost[k])),16,FG)
  g.label(Vector2(px,y+229),k,14,MUTED,108)
  i+=1
 mark("shield",Vector2(x+19,y+335),31,MINT)
 g.label(Vector2(x+46,y+330),"После возрождения",16,MUTED)
 g.label(Vector2(x+46,y+354),"Защита от атак на %d с"%g.cfg.recovery.shield,17,MINT)
 button(x+405,y+303,331,"Возродиться","new",true,63)

const DEFAULT_KEYS=["bag","map","base"]
var slot=0
func shortcuts():
 var picks=g.extra.get("shortcuts",DEFAULT_KEYS)
 if not picks is Array or picks.size()!=3:return DEFAULT_KEYS.duplicate()
 for key in picks:
  if key not in links:return DEFAULT_KEYS.duplicate()
 if picks[1]==picks[2] or "bag" in picks.slice(1):return DEFAULT_KEYS.duplicate()
 return picks.duplicate()
func navigation():
 var a=shortcuts()
 return ["camera",a[0],"hub"] if minimal() else ["camera",a[1],"bag",a[2],"hub"]
func bind_key(k):
 if k=="reset":
  g.extra.shortcuts=DEFAULT_KEYS.duplicate()
 elif k in links:
  var a=shortcuts()
  if slot>0:
   if k=="bag":return
   if a[3-slot]==k:a[3-slot]=a[slot]
  a[slot]=k
  g.extra.shortcuts=a
 else:return
 g.store()
func shortcut_page():
 var w=g.screen.x
 heading("Быстрые кнопки","Выбери место и раздел")
 button(w-281,7,174,"Сбросить","bind:reset",false,46)
 var a=shortcuts()
 var sw=(w-80.)/3
 for i in 3:
  button(30+i*(sw+10),75,sw,["Мини","Слева","Справа"][i]+"  ·  "+names[links.find(a[i])],"slot:"+str(i),i==slot,50)
 g.label(Vector2(32,151),"В компактном режиме видна одна кнопка." if slot==0 else "В полном режиме рюкзак всегда в центре. Занятые кнопки меняются местами.",16,MUTED)
 var bw=(w-90.)/4
 for j in links.size():
  var x=30+(j%4)*(bw+10)
  var y=164+(j/4)*70
  var locked=slot>0 and links[j]=="bag"
  var active=links[j]==a[slot]
  tile(x,y,bw,62,PANEL if not locked else INK,AMBER if active else RIM)
  mark("helm" if j==15 else links[j],Vector2(x+32,y+31),48)
  g.text_b(Vector2(x+64,y+37),names[j],17,AMBER if active else MUTED if locked else FG)
  if active:mark("check",Vector2(x+bw-15,y+14),17,AMBER)
  if not locked:hot(x,y,bw,62,"bind:"+links[j])
