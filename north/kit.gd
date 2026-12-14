extends RefCounted
var g
var s
var weapons
var selected=""
var category=0
var offset=0
var selected_stack=0
var assign=false
var discard=false
var ordered=false
var forge_tab=0
var lab_tab=0
var lab_mode=0
var lab_page=0
var stacks=[]
var gear=["Шлем","Броня","Сапоги","Фонарь","Топор","Кирка","Рюкзак"]
func init(game):
 g=game
 weapons=g.cfg.weapons
 g.extra.merge({"kit":{}})
 s=g.extra.kit
 s.merge({"gun":-1,"off":[],"belt":["Ягоды","Вода","Бинт","Аптечка"],"wear":{},"overflow":{},"cuts":{},"reserve":{}})
 s.gun=int(s.gun)
 if s.gun>=weapons.size() or s.gun< -1:s.gun=-1
 forge_tab=1 if s.gun>=10 else 0
func weapon_icon(i):
 if i>=10:return weapons[i][11]
 return ["hammer","blade","blade","hammer","gun","long","long","long","long","gun"][i]
func ammo_bundle():return 30+3*int(g.run.s.tech[74])
func weapon_level(i):return int(weapons[i][9]) if i>=10 else 1
func module_index(i):return 26+i if i<10 else 64+i-10
func weapon_power(i):
 return weapons[i][2]+5*g.run.s.tech[module_index(i)]+7*g.run.s.tech[0]+3*g.run.s.skills[1]
func weapon_interval(i):return weapons[i][3]/(1+.1*g.run.s.tech[2])
func weapon(key):
 for j in weapons.size():
  if weapons[j][0]==key:return j
 return -1
func equipped(key):
 if g.bag.get(key,0)<=0 or s.wear.get(key,0)>=100:return false
 if key in gear:return not key in s.off
 return s.gun>=0 and weapon(key)==s.gun
func outfit():
 var out={}
 for key in gear:
  if equipped(key):out[key]=1
 return out
func capacity():return (60 if equipped("Рюкзак") else 30)+int(g.extra.get("trails",{}).get("slots",0))
func family(k):
 if weapon(k)>=0 or k=="Заряды":return 1
 if k in gear or k in ["Компас","Амулет","Термос"]:return 2
 if k in g.life.effects or k=="Корм":return 3
 return 4
func stack_limit(k):return 1 if weapon(k)>=0 else 99
func piles(k):
 var n=int(g.bag.get(k,0))
 var step=stack_limit(k)
 var result=[]
 # Keep only the manual boundaries. The last stack can grow with new loot.
 var cuts=s.cuts.get(k,[])
 for i in range(cuts.size()-1):
  if n<=0:break
  var value=clampi(int(cuts[i]),1,mini(n,step))
  result.append(value)
  n-=value
 while n>0:
  result.append(min(step,n))
  n-=step
 if cuts.size() and result.size()<=1:s.cuts.erase(k)
 return result
func used():
 var count=0
 for k in g.bag:count+=piles(k).size()
 return count
func stash_extra():
 # Rewards are never lost. Send the newest spare stacks to the reserve.
 var free=capacity()-used()
 if free>=0:return
 var keys=g.bag.keys()
 keys.reverse()
 for k in keys:
  if free>=0:break
  var keep=1 if equipped(k) or k in ["Монеты","Амулет","Компас","Термос"] else 0
  var a=piles(k)
  while free<0 and a.size()>keep:
   var n=a.pop_back()
   s.reserve[k]=s.reserve.get(k,0)+n
   g.bag[k]-=n
   free+=1
func stack_index(k):
 if selected_stack>=stacks.size() or stacks[selected_stack][0]!=k:return 0
 var index=0
 for i in range(selected_stack-1,-1,-1):
  if stacks[i][0]!=k:break
  index+=1
 return index
func rows():
 var index=stack_index(selected)
 var target=-1
 stacks=[]
 var keys=s.reserve.keys() if category==5 else g.bag.keys()
 if ordered:keys.sort()
 for k in keys:
  var first=stacks.size()
  if category==5:
   if s.reserve[k]>0:stacks.append([k,int(s.reserve[k])])
  elif category==0 or category==family(k):
   for n in piles(k):stacks.append([k,n])
  if k==selected and stacks.size()>first:target=mini(first+index,stacks.size()-1)
 if target==-1:
  discard=false
  assign=false
  target=clampi(selected_stack,0,maxi(stacks.size()-1,0)) if selected!="" else 0
 selected_stack=target
 selected=stacks[target][0] if stacks.size() else ""
 offset=target-target%30
func gain_weapon(i):
 if i<0 or i>=weapons.size():return
 var w=weapons[i]
 if g.bag.get(w[0],0)<=0 and g.run.lv()<weapon_level(i):return g.tell("Нужен уровень %d"%weapon_level(i))
 if s.wear.get(w[0],0)>=100 and g.bag.get(w[0],0)>0:return g.tell("Открой рюкзак для ремонта")
 if g.bag.get(w[0],0)>0:
  s.gun=i
  g.tell("Выбрано • "+w[0])
 elif g.bag.get("Детали",0)>=w[6]:
  g.bag["Детали"]-=w[6]
  g.add(w[0],1)
  s.wear[w[0]]=0
  s.gun=i
  if w[5]>0:g.add("Заряды",25)
  g.tell("Получено • "+w[0])
 else:g.tell("Нужно деталей • %d"%w[6])
func move_reserve(k):
 if category==5:
  var amount=mini(99,int(s.reserve.get(k,0)))
  if amount<=0:return
  var a=piles(k)
  var room=(capacity()-used())*stack_limit(k)
  if not a.is_empty():room+=stack_limit(k)-a.back()
  amount=mini(amount,room)
  if amount<=0:return g.tell("Сначала освободите ячейку")
  g.add(k,amount)
  s.reserve[k]-=amount
  if s.reserve[k]==0:s.reserve.erase(k)
  g.tell("В рюкзак • %s +%d"%[k,amount])
 else:
  if equipped(k):return g.tell("Сначала снимите предмет")
  var amount=stacks[selected_stack][1]
  s.reserve[k]=s.reserve.get(k,0)+amount
  g.bag[k]-=amount
  s.cuts.erase(k)
func act(k):
 var parts=k.split(":")
 var n=int(parts[1]) if parts.size()>1 else 0
 var key=selected
 var pending=discard
 discard=false
 assign=false
 match parts[0]:
  "filter":
   category=n
   offset=0
   selected=""
   return
  "slot":
   rows()
   if 0<=n and n<stacks.size():
    selected_stack=n
    selected=stacks[n][0]
   return
  "sort":
   ordered=not ordered
   return
  "scroll":
   offset=offset+30 if offset+30<stacks.size() else 0
   selected_stack=offset
   selected=stacks[offset][0] if stacks.size() else ""
   return
  "assign":
   assign=true
   return
  "belt":
   if key in g.life.effects:s.belt[n]=key
  "consume":g.life.consume(g,key)
  "equip":
   if s.wear.get(key,0)>=100:return g.tell("Сначала отремонтируйте предмет")
   if weapon(key)>=0:s.gun=-1 if equipped(key) else weapon(key)
   elif key in gear:
    if key in s.off:s.off.erase(key)
    elif key=="Рюкзак" and used()>30:g.tell("Сначала освободите лишние ячейки")
    else:s.off.append(key)
  "split":
   var a=piles(key)
   var j=stack_index(key)
   if s.cuts.has(key):s.cuts.erase(key)
   elif j<a.size() and a[j]>1 and used()<capacity():
    var size=int(a[j]/2)
    a[j]-=size
    a.insert(j,size)
    s.cuts[key]=a
   else:g.tell("Нужны свободное место и стопка от 2 шт.")
  "reserve":
   rows()
   if selected!="":move_reserve(selected)
  "discard":
   if equipped(key):return g.tell("Сначала снимите предмет")
   if pending:
    g.bag[key]=max(0,g.bag.get(key,0)-1)
    s.cuts.erase(key)
   else:
    discard=true
    return
  "fix":
   if g.bag.get("Детали",0)<3:return g.tell("Для ремонта нужно 3 детали")
   if s.wear.get(key,0)>0:
    g.bag["Детали"]-=3
    s.wear[key]=0
  "forgepage":
   forge_tab=1-forge_tab
   return
  "armory":gain_weapon(n)
  "ammo":
   if g.bag.get("Детали",0)>=3:
    g.bag["Детали"]-=3
    g.add("Заряды",ammo_bundle())
   else:g.tell("Нужно 3 детали")
  "labtab":
   if lab_mode==1:
    lab_page=posmod(lab_page+n,maxi(1,ceili(g.ui.lab_available().size()/8.)))
   else:
    lab_mode=0
    lab_tab=posmod(lab_tab+n,g.cfg.tech.size()/8)
   return
  "labindex":
   lab_mode=0 if lab_mode==2 else 2
   return
  "labready":
   lab_page=0
   lab_mode=0 if lab_mode==1 else 1
   return
  "labgroup":
   lab_tab=clampi(n,0,g.cfg.tech.size()/8-1)
   lab_mode=0
   return
  "field":
   if g.bag.get(s.belt[n],0)<=0:g.tell("Нет предмета • "+s.belt[n])
   else:g.life.consume(g,s.belt[n])
  "switch":
   for j in range(1,weapons.size()+2):
    var i=(s.gun+1+j)%(weapons.size()+1)-1
    if i==-1 or (g.bag.get(weapons[i][0],0)>0 and s.wear.get(weapons[i][0],0)<100):
     s.gun=i
     break
 g.store()
func desc(k):
 var i=weapon(k)
 if i>=0:
  var w=weapons[i]
  return [w[10] if i>=10 else w[1]+"  /  "+w[7],"Урон %d    Интервал %.2f с"%[weapon_power(i),weapon_interval(i)],"Расход %d   •   Прочность %d%%"%[w[5],100-s.wear.get(k,0)]]
 if k in g.life.effects:
  var a=g.life.effects[k]
  return ["Расходник","Еда +%d    Вода +%d"%[a[0],a[1]],"Здоровье +%d"%a[2] if k!="Антирад" else "Снимает радиацию"]
 if k in g.life.config.clothing:return ["Снаряжение",g.life.config.clothing[k],"Действует при ношении"]
 if k in gear:
  return ["Снаряжение",["Защита +1","Защита +1","Защита +1","Освещает путь ночью","Больше дерева","Больше камня","Ещё 30 ячеек"][gear.find(k)],"Прочность %d%%"%(100-s.wear.get(k,0)) if k not in ["Рюкзак","Фонарь"] else ""]
 for a in g.cfg.special:
  if k==a[0]:return ["Редкость Марты",a[2],"Действует в рюкзаке"]
 var info={"Заряды":"Для дальних атак","Корм":"Тренировка питомцев","Детали":"Арсенал и технологии","Монеты":"Рынок и торговец","Нефть":"Переработка в топливо","Топливо":"Улучшение технологий"}
 for recipe in g.life.recipes:
  if k in recipe[2]:return ["Материал","Для создания • "+recipe[0],"Запас %d"%g.bag.get(k,0)]
 return ["Припасы",info.get(k,"Складской запас"),""]
func wear(key,n):
 n*=1-.1*g.run.s.tech[72 if weapon(key)>=0 else 73]
 s.wear[key]=min(100,s.wear.get(key,0)+n)
 if s.wear[key]>=100:
  if weapon(key)>=0:s.gun=-1
  elif not key in s.off:s.off.append(key)
  g.tell("Нужен ремонт • "+key)
func fight():
 var i=s.gun
 if i<0:return false
 var w=weapons[i]
 if not equipped(w[0]) or s.wear.get(w[0],0)>=100:
  s.gun=-1
  return false
 if g.bag.get("Заряды",0)<w[5]:return false
 var a=g.run.s.tech
 var reach=w[4]+(a[7]*30 if w[5]>0 else a[75]*5)
 var e=g.focus.choose(reach)
 if e==null:return true
 g.cooldown=weapon_interval(i)
 g.attack_period=g.cooldown
 var previous_kills=g.kills
 g.life.s.energy=max(0,g.life.s.energy-1)
 g.view.strike(e,w[5]>0)
 g.tone(1)
 if w[5]>0:
  g.run.emit_noise(g.run.senses.ranged*(1-.08*a[79]))
  g.bag["Заряды"]-=w[5]
 else:g.run.emit_noise(g.run.senses.melee)
 var damage=weapon_power(i)*g.focus.bonus()
 if g.run.night():damage*=1+.05*a[76]
 if randf()<.05*a[11]+(.18 if w[7]=="Точность" else 0):damage*=2
 match w[7]:
  "Холод":e.slow=1.6
  "Кража сил":g.life.s.energy=min(100,g.life.s.energy+5)
  "Волна","Цепь":
   var left=3
   for foe in g.mobs.duplicate():
    if foe!=e and left>0 and foe.pos.distance_to(e.pos)<(120 if w[7]=="Цепь" else 68):
     deal(foe,damage*.51)
     left-=1
  "Серия":damage*=1.25 if e.hp<e.max*.5 else 1
  "Кольцо":
   for foe in g.mobs.duplicate():
    if foe!=e and foe.pos.distance_to(g.hero)<=reach:deal(foe,damage*.45)
  "Вампиризм":g.hp=min(g.max_health(),g.hp+2)
  "Стужа":
   for foe in g.mobs:
    if foe.pos.distance_to(g.hero)<=reach:foe.slow=2.2
  "Скачок":g.dash_cd=max(0,g.dash_cd-.2)
  "Рикошет":
   var second=g.nearest(g.mobs.filter(func(foe):return foe!=e),e.pos,145)
   if second:deal(second,damage*.72)
  "Разгон":damage*=1+.5*min(1,e.pos.distance_to(g.hero)/w[4])
  "Луч":
   var axis=g.hero.direction_to(e.pos)
   var left=2
   for foe in g.mobs.duplicate():
    if foe==e:continue
    var delta=foe.pos-g.hero
    if delta.dot(axis)>0 and delta.length()<=reach and absf(delta.cross(axis))<=24:
     deal(foe,damage*.7)
     left-=1
     if left==0:break
  "Нова":
   if e.boss>=0:damage*=1.4
 deal(e,damage)
 g.life.s.energy=min(100,g.life.s.energy+(g.kills-previous_kills)*a[78])
 wear(w[0],.25)
 return true
func deal(e,damage):
 if e.boss>=0:damage*=1+.04*g.run.s.tech[77]
 g.run.hit(e,roundi(damage))
