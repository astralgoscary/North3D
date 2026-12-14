extends Node3D
var f
var wall=[]
var hero
var dog
var puppy
var mature_at=0.
var pos=Vector2(0,9)
var aim=Vector2.UP
var spawn=Vector2(0,9)
var objects=[]
var near=-1
var hearths=[]
var lantern
var lamps=[]
var electric
var firelight
func build(view):
 f=view.f
 var g=view.g
 view.add_child(self)
 var clear=preload("res://land.gd").new()
 add_child(clear)
 clear.f=f
 clear.zone=0
 clear.site=0
 clear.rng.seed=38
 f.finish=.65
 f.box(0,-.14,0,86,.28,78,"526d49")
 for i in 220:
  var x=clear.rr(-23,23)
  var z=clear.rr(-16,16)
  f.ring(Vector3(x,.004, z),clear.rr(.8,2.2),.005,.95,1,"5b774b",6)
 var dirt=f.part(self)
 dirt.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var grade=int(g.fort.s.level)
 var floor_set=[["866f50","93795a"],["926748","a77b53"],["53666a","5e7275"],["374b58","405666"]][grade]
 for i in 20:
  for j in range(-5,10):
   f.box((i-9.5)*1.52,.028,(j-4.5)*1.52,1.49,.044,1.49,floor_set[(i+j)%2])
   if grade>0:
    var x=(i-9.5)*1.52
    var z=(j-4.5)*1.52
    if grade==1:
     for d in [-.38,0,.38]:f.box(x+d,.051,z,.014,.004,1.46,"694c36")
    elif i in [8,11]:
     f.box(x+(.59 if i==8 else -.59),.054,z,.09,.006,1.27,"e5ac54" if grade==2 else "84e1ce")
 for s in [-1,1]:
  for j in 20:
   f.box((j-9.5)*1.52,.057,(-15.101 if s<0 else 7.501),1.32,.009,.059,"dab573")
  for j in range(-5,10):
   f.box(s*15.11,.057,(j-4.5)*1.52,.061,.009,1.34,"dab573")
  for j in 6:
   f.box(s*.886,.029,-17.82+j*.391,.088,.033,.273,"efb043")
 f.part(self)
 for i in 110:
  var a=i*2.4
  var at=Vector3(20*cos(a),0,14*sin(a))*clear.rr(1.0,1.42)
  if at.z< -7:at.z-=8
  if abs(at.x)<12 and at.z<0:at.z=minf(at.z,-25)
  var tree=clear.pickup(at,0)
  tree.scale*=clear.rr(.7,1.53)
 for key in g.extra.blocks:
  var b=g.extra.blocks[key]
  var i=int(key)
  var p=g.base.point(i)
  var col=["9f6637","8a8a7a","697484","364756"][int(b.tier)-1]
  var size=Vector2(.57,.51)
  match b.name:
   "Стена","Окно","Дверь","Ворота":
    for s in [-1,1]:f.box(.669*s,1,0,.162,2,.22,"453932")
    f.box(0,2,0,1.5,.164,.205,col)
    if b.name in ["Дверь","Ворота"]:
     f.box(.547,.99,-.525,.12,1.95,1.13,col)
     size=Vector2.ZERO
    else:
     for j in 9:
      if b.name=="Окно" and j in [4,5,6]:continue
      var plank=Color(col).lightened(.055) if j%3==1 else Color(col)
      f.box(0,.116+.21*j,0,1.33,.195,.139,plank)
     size=Vector2(.75,.095)
   "Пол":
    for j in 8:f.box(0,.025,(j-3.5)*.19,1.5,.05,.174,col)
    size=Vector2.ZERO
   "Кровать":
    f.box(0,.24,0,1.4,.48,.84,col)
    f.box(0,.525,0,1.43,.132,.855,"e8d9a8")
    f.box(.228,.612,0,.92,.115,.87,"407075")
    f.roundform(Vector3(-.46,.653,0),.42,.178,.724,"f3efd2")
    f.barrel(Vector3(.57,.723,-.401),Vector3(.57,.723,.401),.128,"286061",8)
    for s in [-1,1]:f.barrel(Vector3(.57,.723,.24*s),Vector3(.57,.723,.3*s),.134,"d8b170",8)
   "Сундук":
    f.box(0,.345,0,1.24,.66,.83,col)
    for s in [-1,1]:f.box(s*.38,.36,0,.123,.72,.851,"243038")
    f.box(0,.49,.447,.215,.169,.061,"f2ad38")
   "Колодец","Костёр":
    for j in 10:
     var a=j*TAU/10
     var h=.24 if b.name=="Костёр" else .75
     f.ring(Vector3(.501*cos(a),h/2,.501*sin(a)),.32,h,.32,.9,"899192",6)
     if h<.3:f.ring(Vector3(.185*cos(a),.224,.185*sin(a)),.211,.48+.26*sin(j),.22,.04,"ff8229" if j%2 else "ffbc38",5)
    if b.name=="Колодец":f.ring(Vector3.UP*.36,.95,.2,.95,1,"4dacc6")
   "Огород":
    f.box(0,.12,0,1.44,.24,1.44,"5c3924")
    for j in (12 if b.time>0 else 0):f.ring(Vector3((j%4-1.5)*.28,.34,(floor(j/4.0)-1)*.31),.14,.26,.12,1.54,"74af48",6)
   "Верстак":
    f.box(0,.84,0,1.41,.162,.86,col)
    for x in [-.56,.56]:
     for z in [-.32,.32]:f.box(x,.393,z,.125,.79,.125,"4e3f33")
    f.box(.34,1.035,.064,.55,.26,.35,"365867")
   "Турель":
    f.ring(Vector3.UP*.56,.85,1.12,.85,.55,"334755")
    f.box(0,1.35,0,.88,.5,.69,"bc6224")
    f.box(0,1.39,.36,.46,.137,.1,"89fcfa")
   "Лампа":
    f.ring(Vector3.UP*.18,.52,.36,.52,.62,"394753",8)
    f.box(0,1.17,0,.107,2.2,.107,"536274")
    f.box(0,2.1,0,.38,.43,.38,"fff1bd" if g.life.powered(g) else "788b94")
    for y in [1.84,2.36]:f.box(0,y,0,.5,.09,.5,"223548")
    for x in [-.19,.19]:f.box(x,2.1,.19,.032,.49,.035,"455560")
    if b.hp>0:lamps.append(Vector3(p.x,2.12,p.y))
    size=Vector2(.21,.21)
   "Печь":
    f.ring(Vector3.UP*.55,1.29,1.1,1.29,.83,"7b4531",10)
    f.ring(Vector3.UP*1.22,1.1,.27,1.1,.53,"46525a",10)
    f.ring(Vector3.UP*1.64,.44,.63,.44,.82,"303a43",8)
    f.ring(Vector3.UP*1.96,.51,.12,.51,1,"819197",8)
    f.box(0,.48,.55,.79,.57,.18,"25282c")
    for j in 5:f.box((j-2)*.139,.47,.65,.097,.29+.09*sin(j),.02,"ff9d2d" if j%2 else "ffd45a")
   "Генератор":
    f.box(0,.51,0,1.2,.82,.81,"ce7529")
    for x in [-.62,.62]:
     for z in [-.45,.45]:f.box(x,.5,z,.081,1,.085,"263843")
     for y in [.08,.99]:f.box(x,y,0,.087,.094,.99,"263843")
    for j in 6:f.box(-.27,.29+.083*j,.418,.43,.048,.043,"293844")
    f.box(.3,.56,.42,.41,.47,.068,"374956")
    f.box(.3,.65,.461,.28,.098,.033,"69f2ba" if g.life.powered(g) else "f36942")
    f.ring(Vector3(.29,.96,0),.24,.12,.24,.89,"364852")
   "Холодильник":
    f.box(0,.91,0,1.08,1.82,.86,"37576a")
    for y in [.62,1.51]:
     f.box(0,y,.47,1.04,1.11 if y<1 else .57,.095,"b8d4ca")
     f.box(-.39,y,.55,.068,.37,.07,"345563")
    for j in 5:f.box(.548,1.31+j*.07,0,.024,.031,.48,"213341")
   "Химстанция","Оружейный стол":
    f.box(0,.44,0,1.27,.86,.84,"385561")
    f.box(0,.91,0,1.44,.112,.97,"acb9b1")
    for j in 3:
     f.box(0,.19+.25*j,.435,1.16,.216,.045,"547178")
     f.box(0,.22+.25*j,.475,.37,.052,.054,"dec492")
    if b.name=="Химстанция":
     for j in 4:
      var x=(j-1.5)*.293
      f.ring(Vector3(x,1.13,.09*sin(j)),.27,.33,.27,.48,["36c6ac","7ab9dc","d5db63","d87652"][j],8)
      f.ring(Vector3(x,1.37,.09*sin(j)),.11,.19,.11,1,"bce0de",8)
    else:
     f.box(0,1.3,-.39,1.31,.71,.082,"283b43")
     for j in 5:f.box((j-2)*.215,1.33,-.32,.081,.26+.21*cos(j),.079,"eab043")
     f.ring(Vector3(.27,1.12,.12),.55,.33,.51,.63,"6b816b",8)
     f.box(.27,1.11,.357,.37,.12,.07,"243645")
   "Вольер":
    f.box(0,.09,0,1.47,.14,1.43,"835d42")
    f.box(-.16,.45,-.17,.92,.62,.84,"bb804d")
    f.box(-.16,.38,.263,.39,.47,.032,"30272b")
    f.ring(Vector3(-.16,.65,.266),.39,.19,.051,.57,"30272b",8)
    for side in [-1,1]:
     f.rod(Vector3(-.16,.995,-.17),Vector3(-.16+side*.595,.697,-.17),.093,"397673",1.078)
     for j in 6:f.box(side*.681,.44,-.61+j*.239,.058,.63,.058,"e4b97b")
     f.box(side*.681,.74,0,.079,.086,1.4,"8f5937")
    f.ring(Vector3(.41,.212,.426),.33,.154,.33,1.15,"cf622d")
    f.ring(Vector3(.41,.294,.426),.302,.017,.302,1,"65c5d9")
   _:
    for j in 5:f.ring(Vector3((j-2)*.25,.35,0),.21,.67,.22,.04,col,5)
  furnish(b.name,col,b.time,b.tier)
  var part=f.part(self,Vector3(p.x,.05,p.y))
  if b.name in ["Костёр","Печь"] and b.hp>0:hearths.append(part.position+Vector3.UP*.62)
  if b.rot:part.rotation.y=PI/2
  if not puppy and b.name=="Вольер" and b.hp>0:
   for j in range(g.pack.s.list.size()-1,-1,-1):
    var d=g.pack.s.list[j]
    if g.pack.adult(d):continue
    puppy=view.Figure.new()
    mature_at=d.adult
    part.add_child(puppy)
    puppy.dog(f,4+d.breed)
    puppy.scale=Vector3.ONE*.48
    puppy.position=Vector3(-.17,.17,.48)
    puppy.rotation.y=-.45
    break
  if b.hp<=0:part.scale.y=.15
  if b.rot:size=Vector2(size.y,size.x)
  if size.x>0:wall.append([p,size,part])
  objects.append([p,i])
 perimeter(view)
 camp(view)
 hero=view.Figure.new()
 add_child(hero)
 hero.human(f,-1,0,false,int(g.run.s.look),g.extra.lens,g.routes.paint())
 hero.equipment(f,g.kit.outfit())
 hero.arm(f,g.kit.s.gun)
 dog=view.Figure.new()
 add_child(dog)
 dog.dog(f,g.pack.model())
 dog.position=Vector3(pos.x-1,0,pos.y)
func camp(view):
 # The landing is flush with the plot. All standing props lie outside the walk limits.
 for j in 9:
  var z=7.76+j*.288
  f.box(.047*sin(j*7),.028,z,2.84+.135*cos(j),.056,.261,"916542" if j%3 else "805437")
  for s in [-1,1]:
   f.box(1.108*s,.062,z,.053,.014,.053,"344654")
 for s in [-1,1]:
  f.box(1.108*s,.014,8.94,.168,.029,2.57,"453932")
  for j in 5:
   f.ring(Vector3(s*(1.8+.51*j),.027,10.18+.056*sin(j)),.33,.139,.26,.69,"69706b",6)
 # A low supply stack with a hurricane lamp on the right of the starting view.
 f.pivot(Vector3(3.02,0,10.77),-.14)
 f.box(0,.441,0,1.13,.873,.775,"814829")
 for s in [-1,1]:
  f.box(.422*s,.45,0,.102,.915,.825,"344654")
  for j in 3:f.box(0,.153+j*.282,s*.397,1.12,.245,.027,"a16e3d")
 f.box(0,.905,0,1.184,.102,.822,"bd8850")
 for j in 3:
  var base=Vector3(.816+.297*(j%2)+.148*(j/2),.163+.266*(j/2),-.39)
  f.barrel(base,base+Vector3.BACK*.817,.144,"603c2b",7)
  f.barrel(base-Vector3.BACK*.018,base,.116,"d49752",7)
 f.ring(Vector3.UP*1.021,.384,.121,.384,.887,"344654")
 f.ring(Vector3.UP*1.297,.246,.452,.246,.943,"f8e595")
 f.ring(Vector3.UP*1.574,.415,.105,.415,.56,"344654")
 for s in [-1,1]:f.box(s*.151,1.314,0,.036,.477,.036,"344654")
 f.barrel(Vector3(0,1.625,0),Vector3(0,1.722,0),.092,"bf8038",6)
 # Two stacked canvas expedition bags with buckles and an enamel mug.
 for i in 2:
  var x=-.89+i*.052
  var y=.202+i*.339
  f.roundform(Vector3(x,y,0),.786,.461,.694,"526358" if i==0 else "ae622f")
  for s in [-1,1]:
   f.box(x+s*.174,y,0,.071,.422,.637,"402f28")
   f.box(x+s*.174,y+.011,.323,.097,.087,.034,"d8b170")
 f.ring(Vector3(-.88,.868,.014),.176,.216,.176,1.12,"d9d5b4")
 f.ring(Vector3(-.88,.977,.014),.164,.008,.164,1,"623626")
 f.box(-.767,.885,.014,.089,.092,.038,"c5dace")
 f.pivot()
 # A weatherproof direction board stands just beyond the landing.
 f.pivot(Vector3(-5.74,0,10.37),.23)
 for side in [-1,1]:
  f.box(.764*side,1.153,0,.118,2.306,.129,"594139")
  f.box(.764*side,.19,0,.181,.38,.211,"344654")
 f.box(0,1.573,0,1.89,1.26,.11,"ae7641")
 f.box(0,1.573,.067,1.726,1.114,.046,"243c43")
 f.box(0,2.283,0,2.094,.152,.527,"397673")
 f.box(0,2.359,0,2.168,.066,.532,"97b49f")
 for j in 3:
  var x=-.505+j*.51
  f.box(x,1.525,.104,.407,.602+.09*sin(j),.019,"e6cb91" if j!=1 else "c8d3b5")
  for k in 3:f.box(x,1.372+k*.081,.116,.291-.04*k,.027,.009,"846a4b")
  f.box(x,1.77,.131,.054,.054,.028,"bc482b")
  f.box(x,1.621,.111,.263,.106,.014,"798a73")
 f.pivot()
 var level=view.g.fort.s.level
 if level==0:
  for s in [-1,1]:
   tent(Vector3(6.6*s,0,-21.14),-.19*s,"c07137" if s>0 else "458689")
 # Lights run along the outer edge even before the first wall is built.
 var h=3.75 if level==3 else 2.87
 for x in [-12,-3,3,12]:
  f.box(x,h*.5,-18.53,.157,h,.157,"594139")
  f.box(x,h-.175,-18.53,.211,.137,.211,"e6ac56")
  f.ring(Vector3(x,h+.126,-18.53),.259,.252,.259,.92,"ffc050",6)
 for x in [-12,3]:
  var prev=Vector3(x,h,-18.53)
  for j in range(1,11):
   var tip=Vector3(x+j*.9,h-.631*sin(PI*j/10),-18.53)
   f.rod(prev,tip,.033,"243038")
   f.box(tip.x,tip.y-.06,tip.z,.084,.136,.084,"243038")
   f.ring(tip-Vector3.UP*.196,.136,.166,.136,.88,"f8e595" if j%3 else "ff8229",6)
   prev=tip
 # Signal posts at the entrance, outside the building grid.
 for side in [-1,1]:
  f.pivot(Vector3(1.94*side,0,10.63),0)
  var metal="364750" if level>1 else "724632"
  var glow="88ffdc" if view.g.life.powered(view.g) else "ffbf59"
  f.box(0,.21,0,.56,.42,.58,"36424b")
  f.box(0,.93,0,.22,1.76,.22,metal)
  for j in level+1:f.box(0,.62+j*.18,0,.26,.092,.26,glow)
  f.box(0,1.72,0,.48,.12,.48,"203243")
  f.ring(Vector3(0,1.99,0),.19,.43,.19,1.,glow,8)
  f.box(0,2.25,0,.53,.12,.53,metal)
  if level>=2:
   f.box(side*.4,1.58,0,.71,.055,.055,"d2cec0")
   f.box(side*.5,1.12,0,.45,.86,.044,"177775")
   f.box(side*.5,1.19,0,.3,.085,.05,"f2db9e")
   f.box(side*.5,1.19,0,.085,.3,.05,"f2db9e")
  f.pivot()
 for i in 7:
  f.box(0,.029,7.78+i*.39,3.16,.056,.37,"72503b" if level<2 else "465564")
  for side in [-1,1]:f.box(1.41*side,.062,7.78+i*.39,.068,.013,.28,"ffd080")
 f.part(self)
 electric=OmniLight3D.new()
 add_child(electric)
 electric.visible=false
 electric.light_color=Color("ffe6b9")
 electric.light_energy=5.4
 electric.omni_range=7
 lantern=OmniLight3D.new()
 add_child(lantern)
 lantern.position=Vector3(2.96,1.49,10.44)
 lantern.light_color=Color("ffac56")
 lantern.omni_range=6
 lantern.light_energy=3.6
 firelight=OmniLight3D.new()
 add_child(firelight)
 firelight.light_color=Color("ff9037")
 firelight.omni_range=5.6
func tent(at,yaw,col):
 f.pivot(at,yaw)
 f.box(0,.115,0,4.435,.21,3.573,"49382a")
 var apex=Vector3(0,2.667,1.82)
 for s in [-1,1]:
  var foot=Vector3(s*2.19,.18,1.82)
  f.rod(apex-Vector3.BACK*1.82,foot-Vector3.BACK*1.82,.105,col,3.672)
  f.face(foot,apex,Vector3(s*.761,.18,1.82),foot,col)
  f.rod(apex,foot,.095,"f2bd73")
  f.rod(apex,Vector3(s*.761,.18,1.82),.08,"d99852")
  f.rod(foot+Vector3.UP*.943-Vector3.RIGHT*s*.82,foot+Vector3.RIGHT*s*.69,.036,"e7c488")
  f.box(s*2.88,.208,1.82,.106,.417,.106,"61462f")
 f.face(Vector3(-.76,.18,1.788),apex,Vector3(.76,.18,1.788),Vector3(-.76,.18,1.788),"332a25")
 f.box(0,.214,1.274,1.218,.191,1.83,"627b63")
 f.box(0,.343,.945,.786,.181,.471,"e3d6ae")
 f.rod(apex,apex+Vector3.DOWN*.694,.046,"49382a")
 f.ring(apex+Vector3.DOWN*.79,.267,.31,.267,.811,"ffc050",6)
 f.pivot()
func lighting(view):
 var night=view.darkness>.002
 view.lamp.visible=night
 view.lamp.position=hero.position+Vector3.UP*1.9
 electric.visible=not lamps.is_empty() and view.g.life.powered(view.g)
 if electric.visible:
  var nearest_lamp=lamps[0]
  for lamp in lamps:
   if hero.position.distance_squared_to(lamp)<hero.position.distance_squared_to(nearest_lamp):nearest_lamp=lamp
  electric.position=nearest_lamp
 lantern.visible=night
 lantern.light_energy=3.6*view.darkness
 # Share one light between active fires, independent of the number of built tiles.
 var nearest=Vector3(0,2.13,-17.26)
 var distance=64.0
 for p in hearths:
  var d=hero.position.distance_squared_to(p)
  if d<distance:
   distance=d
   nearest=p
 firelight.position=nearest
 firelight.visible=night or distance<64
 firelight.light_energy=3.9+.37*sin(view.time*10)+.18*sin(view.time*17) if distance<64 else 4.2*view.darkness
func furnish(kind,col,harvest,tier):
 var steel="344654"
 var brass="f5b649"
 match kind:
  "Стена","Дверь","Ворота","Окно":
   for side in [-1,1]:
    f.box(.671*side,.174,0,.205,.361,.254,steel)
    f.box(.671*side,1.844,0,.202,.094,.253,steel)
    f.box(.671*side,1.84,.133,.041,.047,.038,brass)
   if tier>1:
    f.box(0,2.112,0,1.511,.075,.302,steel)
    for i in int(tier)-1:f.box(-.119*(tier-2)+.238*i,2.013,.113,.131,.077,.048,brass)
   if tier>=3:
    for side in [-1,1]:
     f.box(.662*side,.996,0,.214,1.519,.264,"43525a")
     f.box(.662*side,1.417,0,.218,.085,.271,"d79542")
    if tier==4:f.box(0,2.198,0,1.32,.109,.213,"98acaa")
   if kind=="Окно":
    f.box(0,.85,0,1.34,.07,.37,col)
    for side in [-1,1]:f.box(.33*side,1.168,0,.034,.641,.073,steel)
   if kind=="Стена":
    f.rod(Vector3(-.61,.26,.096),Vector3(.61,1.81,.096),.104,"633c29" if tier<3 else steel)
    if tier>=3:f.rod(Vector3(.61,.26,.101),Vector3(-.61,1.81,.101),.104,steel)
   if kind in ["Дверь","Ворота"]:
    f.box(.46,1,-.942,.081,.059,.173,brass)
    for j in 3:f.box(.475,.27+.703*j,-.52,.04,.091,1.05,steel)
  "Пол":
   for side in [-1,1]:f.box(.581*side,.06,0,.049,.017,1.51,"5e442f")
  "Кровать":
   for side in [-1,1]:
    f.box(.695*side,.318,0,.061,.57,.909,steel)
    f.box(.486*side,.682,0,.044,.018,.89,"c4c795")
   f.box(.433,.685,0,.044,.021,.893,"c4c795")
  "Сундук":
   f.box(0,.712,0,1.243,.079,.823,"785334" if tier<3 else "64737a")
   f.box(0,.755,0,.347,.028,.27,"e6be6f")
   f.box(0,.774,0,.168,.019,.179,"794c34")
   f.box(0,.578,0,1.308,.062,.885,steel)
   for side in [-1,1]:
    f.box(side*.38,.75,0,.123,.043,.852,steel)
    f.box(side*.612,.286,0,.076,.072,.284,brass)
    f.box(side*.446,.173,.419,.128,.156,.058,steel)
   f.box(0,.497,.492,.043,.068,.031,steel)
  "Колодец":
   for side in [-1,1]:
    f.box(.493*side,1.,0,.089,1.67,.119,col)
    f.rod(Vector3(0,1.999,0),Vector3(.76*side,1.677,0),.096,"91472e",1.29)
   f.barrel(Vector3(-.64,1.393,0),Vector3(.64,1.393,0),.074,steel)
   f.box(0,1.064,0,.023,.596,.023,"ecbe7f")
   f.ring(Vector3.UP*.73,.194,.238,.196,1.17,steel)
   f.box(0,2.034,0,.127,.096,1.351,"cd763a")
   f.barrel(Vector3(.671,1.393,0),Vector3(.671,1.169,0),.037,brass,6)
   f.barrel(Vector3(.62,1.169,0),Vector3(.76,1.169,0),.046,"603c2b",6)
   for j in 4:f.barrel(Vector3(-.176+j*.094,1.393,0),Vector3(-.09+j*.094,1.393,0),.122,"d99e57",8)
  "Костёр":
   for j in 4:
    var v=Vector3(cos(j*1.55),0,sin(j*1.55))
    f.barrel(v*.396+Vector3.UP*.111,Vector3.UP*.357,.081,"77371e",7)
  "Огород":
   for side in [-1,1]:
    f.box(.689*side,.216,0,.086,.15,1.46,col)
    f.box(0,.216,.689*side,1.35,.147,.075,col)
   if harvest<=0:return
   for j in 12:
    var p=Vector3((j%4-1.5)*.28,.421,(floor(j/4.0)-1)*.31)
    f.ring(p,.101,.135,.158,.085,"bcd95f",5,Vector3(.133,0,.045))
    if j%2 and harvest<=Time.get_unix_time_from_system():f.ring(p,.108,.097,.111,.65,"d94a26",6)
  "Верстак":
   f.box(0,.248,0,1.219,.085,.64,col)
   for j in 3:f.box(.018*j-.186,.328+j*.08,0,.683,.074,.45,"9e6b39" if j!=1 else "bd8951")
   f.box(0,1.226,-.353,1.32,.61,.089,steel)
   for j in 6:
    f.box(-.515+j*.203,1.272,-.286,.063,.262+.091*sin(j),.057,"b3bbc0")
    f.box(-.515+j*.203,1.176,-.266,.082,.123,.066,brass)
   f.box(-.331,.944,.09,.441,.059,.32,"539eaa")
   for j in 3:f.box(-.385,.979,.019+j*.058,.219,.009,.02,"fff4d4")
  "Генератор":
   f.box(-.284,.938,0,.481,.096,.646,steel)
   for j in 4:f.box(-.284,1.012,-.232+j*.15,.432,.063,.062,"98acaa")
   for s in [-1,1]:
    f.box(0,.939,.451*s,1.227,.081,.065,steel)
    f.box(.304+s*.085,.445,.483,.109,.081,.044,brass)
  "Холодильник":
   f.box(0,.061,.055,1.117,.12,1.011,steel)
   f.box(.177,1.5,.531,.282,.28,.024,"357594")
   for j in 3:
    var a=Vector3(cos(j*PI/3),sin(j*PI/3),0)*.11
    var p=Vector3(.177,1.5,.552)
    f.rod(p-a,p+a,.023,"e3faff")
   f.box(.234,.942,.534,.33,.247,.021,"e6cb91")
   f.box(.251,1.04,.553,.073,.059,.026,"c5462d")
  "Химстанция":
   for s in [-1,1]:f.box(.568*s,1.229,-.342,.047,.611,.061,steel)
   f.box(0,1.541,-.342,1.32,.093,.198,steel)
   f.box(0,1.485,-.309,1.124,.045,.107,"bffff4")
   for j in 4:
    var x=(j-1.5)*.293
    f.ring(Vector3(x,1.487,.09*sin(j)),.137,.069,.137,.86,"805534",6)
    f.box(x,1.104,.09*sin(j)+.114,.137,.081,.029,"eadbb6")
  "Вольер":
   f.box(-.16,1.028,-.17,.113,.093,1.113,"20494c")
   f.box(-.16,.818,.29,.356,.137,.064,"dbaf65")
   for s in [-1,1]:f.box(-.16+s*.224,.407,.267,.058,.502,.059,"f8d496")
   f.box(.409,.217,.426,.081,.075,.365,"f9a550")
  "Печь":
   for j in 2:f.ring(Vector3.UP*(.184+j*.757),1.32-j*.148,.087,1.32-j*.148,.985,steel,10)
   f.box(0,.829,.544,.931,.092,.289,steel)
   f.box(0,1.327,.473,.227,.133,.076,brass)
  "Лампа":
   f.ring(Vector3.UP*2.484,.576,.186,.576,.167,"43525a",6)
   f.ring(Vector3.UP*1.687,.209,.088,.209,1.22,brass,6)
  "Турель":
   for j in 4:f.ring(Vector3.UP*(.196+j*.194),.859-j*.063,.044,.857-j*.063,.98,"64737a",10)
   for side in [-1,1]:f.box(.357*side,1.372,.353,.083,.357,.075,steel)
  "Ловушка":
   f.box(0,.103,0,1.37,.181,.649,steel)
   for side in [-1,1]:f.box(.54*side,.18,0,.083,.053,.668,brass)
func wake(g):
 var bed=g.base.point(int(g.extra.bed))
 for d in [Vector2.DOWN,Vector2.UP,Vector2.LEFT,Vector2.RIGHT]:
  var candidate=bed+d*1.52
  var clear=true
  for o in wall:
   var delta=(candidate-o[0]).abs()-o[1]
   if maxf(delta.x,delta.y)<.25:clear=false
  if clear:
   pos=candidate
   dog.position=Vector3(pos.x,0,pos.y)
   return
func walk(view,dt):
 vendor(view)
 if puppy:
  puppy.visible=Time.get_unix_time_from_system()<mature_at
  puppy.pose(dt,Vector2.ZERO,false,view.time)
 raid_scene(view)
 var g=view.g
 var vec=g.axis.rotated(-view.heading)
 if vec.length()>.01:aim=vec
 pos=(pos+vec*dt*5.2).clamp(Vector2(-17,-18),Vector2(17,10))
 if view.g.radio.present() and pos.x> -4.6 and pos.x< -0.8 and pos.y>6.45 and pos.y<9.76:pos.x=-.8 if pos.x> -2.7 else -4.6
 var behind=Vector2(sin(view.heading),cos(view.heading))
 for o in wall:
  var diff=pos-o[0]
  var d=diff.abs()-o[1]-Vector2.ONE*.242
  if max(d.x,d.y)<0:
   if d.x>d.y:pos.x-=d.x*(1 if diff.x>=0 else -1)
   else:pos.y-=d.y*(1 if diff.y>=0 else -1)
  var along=-diff.dot(behind)
  o[2].visible=not (along>0 and along<2.5 and abs(diff.cross(behind))<.91 and o[2].mesh.get_aabb().size.y>1.55)
 near=-1
 var best=1.74
 for o in objects:
  if pos.distance_to(o[0])<best:
   near=o[1]
   best=pos.distance_to(o[0])
 hero.position=Vector3(pos.x,.09,pos.y)
 lighting(view)
 hero.pose(dt,aim,vec.length()>.01,view.time)
 var dir=hero.position-dog.position
 if dir.length()>1.2:dog.position=dog.position.move_toward(hero.position,dt*6.1)
 dog.pose(dt,Vector2(dir.x,dir.z),dir.length()>1.2,view.time)
 view.camera(dt,hero.position,false)
var stall
var merchant
func vendor(view):
 if not view.g.radio.present():
  if stall:stall.hide()
  return
 if not stall:
  stall=f.node(self,Vector3(-2.7,0,7.96))
  f.box(0,.74,-.72,3.44,1.06,1.35,"217679")
  f.box(0,1.36,-.72,3.47,.19,1.41,"e69034")
  f.box(0,1.74,-.72,3.33,.73,1.285,"29424a")
  f.box(0,2.12,-.72,3.49,.14,1.43,"dfd5ae")
  # Roof rack, parcel ties and split window frame.
  for j in 3:
   var x=(j-1)*1.047
   f.box(x,2.319,-.96,.961,.269,.758,["9f6337","486966","be7735"][j])
   for s in [-1,1]:
    f.box(x+s*.296,2.343,-.96,.068,.304,.789,"344654")
    f.box(x+s*.467,1.761,-.061,.054,.598,.068,"95b0ac")
   f.box(x,1.963,-.065,.726,.062,.031,"57949c")
  f.box(0,.956,-.023,3.41,.103,.081,"e4d6ad")
  for s in [-1,1]:
   f.barrel(Vector3(s*1.18,.36,-.42),Vector3(s*1.18,.36,.073),.354,"192330")
   f.barrel(Vector3(s*1.18,.36,.072),Vector3(s*1.18,.36,.129),.185,"95b0ac")
   for j in 3:
    f.ring(Vector3(s*.964,.0,0)+Vector3(j*.117,1.529,1.204),.086,.19,.084,.75,"59edff" if j==0 else "ffbc38")
   f.ring(Vector3(s*1.483,2.154,1.046),.156,.268,.16,1,"f8e595")
   f.box(s*1.48,1.36,1.04,.089,2.72,.09,"513d32")
   f.box(s*.91,.53,1.18,.82,1.06,.61,"704229")
   f.box(s*.91,1.08,1.18,.89,.106,.65,"eab751")
   f.box(s*.91,1.285,1.18,.48,.32,.41,"527a70")
   f.box(s*.91,.565,1.5,.763,.756,.047,"9f6939")
   for j in 3:
    f.box(s*.91,.358+j*.195,1.533,.699,.156,.04,"704229")
    f.box(s*.91,.358+j*.195,1.569,.198,.038,.048,"e3b25f")
   f.box(s*.91,1.303,1.393,.305,.16,.031,"e8d9ad")
   f.box(s*.91,1.303,1.416,.188,.054,.021,"bc6224")
  for j in 9:
   var col="f89f38" if j%2==0 else "ffedc1"
   f.box(-1.6+j*.4,2.58,.57,.402,.12,2.28,col)
   f.box(-1.6+j*.4,2.43,1.69,.402,.31,.08,col)
   f.ring(Vector3(-1.6+j*.4,2.226,1.69),.188,.111,.083,2.108,col,4)
  f.part(stall)
  merchant=view.Figure.new()
  stall.add_child(merchant)
  merchant.human(f,-1,0,false,1)
  merchant.insignia(f,0)
  merchant.position=Vector3(0,.063,.72)
 stall.show()
 merchant.pose(0,Vector2.ZERO,false,view.time)
var raiders=[]
func perimeter(view):
 var l=view.g.fort.s.level
 if l==0:return
 var c=["","916340","616c75","465668"][l]
 for i in 4:
  var n=36 if i%2==0 else 30
  f.pivot([Vector3(-18,0,-19),Vector3(18,0,-19),Vector3(18,0,11),Vector3(-18,0,11)][i],-PI*i/2)
  for j in n:
   if abs(j-n/2)<2:continue
   var h=1+l*.57
   f.box(j+.5,h/2,0,.97,h,.33*l,c)
   f.box(j+.5,h,0,.99,.156,.37*l,"bf8038")
   if l>=2 and j%4==0:f.box(j+.5,h*.51,0,.38,h+.71,1.32,"313e49")
  if i==0:
   f.box(18,.91,0,4,1.82,.69,"192835")
   for j in 9:f.box(16.25+j*.42,1,0,.15,2,.74,c)
   if l==3:
    f.box(18,2.74,0,7,1.45,2.2,c)
    f.box(18,2.96,1.12,4.27,.32,.2,"101b22")
    f.box(18,1.291,.484,3.862,2.396,.194,"263541")
    f.box(18,1.146,.613,3.39,2.19,.102,"344654")
    for s in [-1,1]:
     f.box(18+1.88*s,1.113,.643,.334,2.24,.42,"64737a")
     f.box(18+2.386*s,1.494,.725,.602,2.957,.661,"344654")
     f.box(18+2.386*s,1.45,1.074,.291,1.762,.074,"192835")
     for j in 6:f.box(18+2.386*s,.738+.282*j,1.127,.255,.123,.022,"ffbc38" if j<4 else "64737a")
     for j in 4:
      f.box(18+s*.879,.275+.516*j,.695,1.608,.109,.092,"1c2b37")
      f.rod(Vector3(18+s*1.73,.542*j,.891),Vector3(18+2.02*s,.542*j+.29,.891),.109,"df9733")
     f.box(18+1.79*s,3.621,0,.288,.396,.274,"ff3a14")
     f.box(18+.031*s,1.083,.761,.038,2.137,.061,"ffc050")
    for j in 3:f.box(16+j*2,2.297,1.14,.44,.18,.16,"ffc050")
    for j in range(-4,5):f.box(18+j*.453,2.978,1.241,.087,.337,.096,"64737a")
    f.barrel(Vector3(18,1.166,.759),Vector3(18,1.166,.883),.498,"192835",16)
    f.barrel(Vector3(18,1.166,.88),Vector3(18,1.166,.941),.394,"64737a",16)
    for j in 6:
     var v=Vector3(cos(j*TAU/6),sin(j*TAU/6),0)
     f.rod(Vector3(18,1.166,.96),Vector3(18,1.166,.96)+v*.333,.083,"df9733")
    f.barrel(Vector3(18,1.166,.964),Vector3(18,1.166,1.025),.146,"344654",8)
    f.box(18,.045,1.547,3.82,.087,1.951,"344654")
  var nmesh=f.part(self)
  if i==2:nmesh.visible=false
func raid_scene(view):
 if view.g.fort.s.wave<=view.g.run.s.time:
  for actor in raiders:actor.hide()
  return
 if not raiders.size():
  for i in 5:
   var man=view.Figure.new()
   add_child(man)
   man.human(f,-1,0,false,3,3)
   man.insignia(f,1)
   raiders.append(man)
 for i in raiders.size():
  var actor=raiders[i]
  actor.position=Vector3((i-2)*3,0,-16+.68*sin(view.time*2+i))
  actor.pose(.03,Vector2.DOWN,true,view.time)
