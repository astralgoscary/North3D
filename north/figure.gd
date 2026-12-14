extends Node3D
var body
var head
var arms=[]
var legs=[]
var knees=[]
var elbows=[]
var phase=0.0
var elite=false
var kind
var canine=false
var tail
var pet_type=0
var walk=0.0
var rush=0.
var lean=0.
var pickup=0.
var swing=0.0
var hit=0.0
var fall=0.0
var scarf
var wag=0.0
var cadence=12.6
var rest_tilt=0.0
var idle_offset=0.0
const TEMPO=[6.2,12.4,5.6,8.6,8.9,7.3,11.1,5.8,10.2,7.0,6.7,8.4,13.4,9.7,5.0]
const POSTURE=[.35,.52,.08,.42,.53,-.01,.98,.08,.29,.23,.42,.26,.54,.65,.13]
const BEND=[.11,.82,.25,.48,.36,.3,.13,.43,.11,.29,.71,.38,.96,.31,.42]
const REACH=[.08,.71,.79,.48,.52,.39,.1,.97,.08,.66,.58,.27,.81,.09,.99]
var old=Vector3.ZERO
const CHARCOAL="202937"
const LEATHER="703826"
const BRASS="f5b649"
const ORANGE="f05320"
const CLOTH="306167"
const DARK="162532"
const STEEL="98acaa"
func human(f,k,zone,big=false,outfit=0,lens=0,paint=[]):
 elite=big
 kind=k
 f.shade(self,1.38,1.07,.062)
 f.polished=true
 var player=k==-1
 if not player:
  cadence=5.1 if big else TEMPO[k]
  rest_tilt=.18 if big else POSTURE[k]
  idle_offset=float(get_instance_id()%97)*.157
 var key="unit%d_%d_%d"%[k,zone,int(big)]
 var skin="c98353" if player else ["9eaf77","86bd8d","af9766","a5c9d1","ac868b"][zone]
 var jacket=CLOTH if player else ["77634e","ae4935","786a4f","556493","968668","6b4050","584941","435566","843844","bf7236","397056","335883","d17621","713750","48536a"][k]
 var pants="394757" if player else "383942"
 var accent=["c5e652","7cfeaa","ffaf43","9cf7ff","ff5827"][zone]
 if player:
  jacket=["306167","8c3527","b0b7ae","364867"][outfit]
  pants=["394757","453230","43525a","252332"][outfit]
  key+="_"+str(outfit)+"_"+str(lens)
 var trim=[ORANGE,"f6c542","39c1ce","d64f79"][outfit] if player else ORANGE
 if player and paint.size() and paint[3]>0:
  jacket=paint[1]
  trim=paint[2]
  key+=paint[1]+paint[2]
 var cached=f.meshes.has(key)
 if not cached:
  f.ring(Vector3(0,.02,0),.405,.2,.29,1.02,pants)
  f.ring(Vector3(0,.33,0),.405,.50,.285,1.34,jacket)
  f.ring(Vector3(0,.62,0),.535,.12,.38,.54,jacket)
  f.ring(Vector3(0,.7,0),.193,.17,.21,1,skin)
  f.ring(Vector3(0,.115,0),.458,.085,.335,1,DARK)
  f.box(0,.12,.18,.097,.063,.03,BRASS if player else STEEL)
  if player:
   for s in [-1,1]:
    f.rod(Vector3(s*.135,.17,.14),Vector3(s*.20,.6,.16),.066,DARK)
    f.box(s*.143,.28,.18,.10,.11,.075,LEATHER)
    f.box(s*.143,.31,.223,.108,.038,.018,"be753b")
    f.box(s*.20,.111,.109,.086,.11,.115,"8a5430")
    f.box(s*.17,.46,.193,.065,.045,.026,BRASS)
   for j in 4:
    f.box(0,.215+.066*j,.174,.026,.038,.023,STEEL)
   for side in [-1,1]:
    f.rod(Vector3(.135*side,.191,-.442),Vector3(.135*side,.49,-.442),.035,DARK)
    f.box(.135*side,.356,-.457,.05,.049,.018,BRASS)
   f.ring(Vector3(0,.44,-.28),.485,.339,.224,.87,"864323",10)
   for side in [-1,1]:
    f.box(side*.188,.393,-.42,.044,.283,.037,"3a3132")
    f.box(side*.206,.208,-.419,.055,.088,.067,STEEL)
    f.box(side*.183,.152,-.098,.091,.137,.124,DARK)
    f.rod(Vector3(side*.222,.544,.168),Vector3(side*.096,.408,.191),.033,trim)
   f.box(0,.36,-.262,.42,.51,.25,LEATHER)
   f.box(0,.345,-.39,.352,.297,.071,"995938")
   f.box(0,.416,-.435,.36,.102,.022,"d4843d")
   f.box(0,.333,-.443,.098,.05,.014,BRASS)
   f.box(0,.16,-.392,.16,.047,.024,ORANGE)
   for s in [-1,1]:
    f.box(s*.2,.344,-.305,.08,.245,.193,DARK)
   f.rod(Vector3(-.26,.58,-.30),Vector3(.26,.58,-.3),.16,["70918a","cd853d","e3dbc2","6b5a91"][outfit])
   for s in [-1,1]:f.box(s*.15,.58,-.30,.046,.183,.183,CHARCOAL)
   # North star on the pack, visible from the chase camera.
   f.box(0,.33,-.468,.24,.173,.022,CHARCOAL)
   var star=Vector3(0,.33,-.488)
   for j in 4:
    var v=Vector3.RIGHT.rotated(Vector3.BACK,PI*.5*j)
    var edge=Vector3(-v.y,v.x,0)*.029
    var tip=star+v*(.105 if j%2==0 else .078)
    f.face(star+edge,tip,star-edge,star+edge,trim)
   f.barrel(star,star+Vector3.FORWARD*.018,.026,"bffff4",6)
   f.rod(Vector3(.184,.52,-.33),Vector3(.184,.98,-.4),.017,DARK)
   f.ring(Vector3(.184,.971,-.399),.035,.056,.036,.93,"ff8229",6)
   for side in [-1,1]:
    f.barrel(Vector3(.252*side,.58,-.3),Vector3(.269*side,.58,-.3),.073,LEATHER,7)
    f.barrel(Vector3(.269*side,.58,-.3),Vector3(.274*side,.58,-.3),.049,trim,7)
   f.ring(Vector3(0,.645,0),.495,.122,.439,.85,trim)
   f.ring(Vector3(0,.698,0),.444,.048,.421,.98,["ff8d33","ffe1a0","d8fbff","fb8aa9"][outfit])
   f.rod(Vector3(-.15,.632,.19),Vector3(.031,.455,.192),.096,trim)
   # Folded map case on one side and a metal canteen on the other.
   f.ring(Vector3(-.247,.354,-.302),.125,.216,.15,.96,"38515f",8)
   f.ring(Vector3(-.247,.483,-.302),.124,.055,.148,.50,STEEL,8)
   f.ring(Vector3(-.247,.52,-.302),.067,.048,.079,1,trim,8)
   f.ring(Vector3(-.247,.339,-.302),.133,.053,.161,1,LEATHER,8)
   f.box(.246,.313,-.33,.099,.219,.175,"ba7239")
   f.box(.256,.397,-.33,.10,.073,.195,"e1aa63")
   f.box(.311,.369,-.33,.02,.056,.044,DARK)
   match outfit:
    0:
     # A compass badge on the chest strap.
     f.barrel(Vector3(-.157,.358,.17),Vector3(-.157,.358,.21),.056,BRASS,8)
     f.barrel(Vector3(-.157,.358,.209),Vector3(-.157,.358,.22),.04,DARK,8)
     f.rod(Vector3(-.181,.336,.222),Vector3(-.133,.38,.222),.017,"bffff4")
    1:
     # Layered travel cape and tassels.
     f.ring(Vector3(0,.582,0),.815,.179,.504,.48,"9e482b",10)
     f.ring(Vector3(0,.499,0),.824,.028,.519,.95,trim,10)
     for side in [-1,1]:
      f.rod(Vector3(side*.09,.51,.238),Vector3(side*.122,.374,.236),.031,BRASS)
    2:
     f.ring(Vector3(0,.634,-.016),.63,.172,.493,.89,"e3dbc2",10)
     for side in [-1,1]:
      f.roundform(Vector3(.235*side,.654,.125),.162,.179,.19,"fff2d7",7)
      f.box(side*.235,.386,-.33,.121,.34,.15,trim)
      f.box(side*.235,.409,-.33,.124,.076,.158,"e3dbc2")
    3:
     for side in [-1,1]:
      for j in 2:
       f.rod(Vector3(.022*side,.33+.074*j,.21),Vector3(.194*side,.429+.074*j,.207),.029,trim)
      f.ring(Vector3(.194*side,.494,-.333),.115,.422,.165,.08,jacket,5,Vector3(.136*side,0,-.201))
  else:
   f.rod(Vector3(-.22,.57,.165),Vector3(.13,.18,.17),.11,"47242c")
   for i in 3:f.box(-.098+.06*i,.48-.071*i,.202,.14,.025,.027,skin)
   for s in [-1,1]:
    f.ring(Vector3(s*.214,.61,0),.126,.10,.122,.69,accent,6)
    if (big and k<10) or k in [2,7,9]:
     for i in 3:f.ring(Vector3(s*(.18+i*.085),.705-i*.035,0),.14,.34,.13,.035,accent,5,Vector3(s*.1,0,-.10))
 body=f.part(self,Vector3(0,.85,0),key)
 if not cached:
  f.ring(Vector3(0,.123,.012),.287,.283,.288,1.1,skin)
  f.ring(Vector3(0,.008,.06),.202,.124,.20,1.34,skin)
  for s in [-1,1]:
   f.box(s*.148,.119,.021,.05,.09,.064,skin)
   f.box(s*.068,.127,.168,.051,.034,.022,DARK if player else "ff3413")
  if player:
   f.ring(Vector3(0,.191,-.022),.345,.22,.35,.96,DARK)
   f.ring(Vector3(0,.319,-.022),.337,.091,.34,.47,jacket)
   f.ring(Vector3(0,.239,-.02),.374,.125,.375,.92,jacket)
   if outfit==1:
    f.ring(Vector3(0,.247,-.015),.555,.054,.518,.94,LEATHER,10)
    f.ring(Vector3(0,.327,-.034),.347,.143,.348,.82,LEATHER)
    f.ring(Vector3(0,.298,-.034),.36,.042,.361,.97,"b86e30")
    f.ring(Vector3(.171,.363,-.017),.055,.204,.085,.07,trim,5,Vector3(.108,.021,-.05))
   elif outfit==2:
    f.ring(Vector3(0,.245,-.051),.444,.355,.407,.72,"e3dbc2")
    f.box(0,.177,.137,.357,.236,.107,DARK)
    f.box(0,.303,.143,.342,.049,.074,trim)
   elif outfit==3:
    for side in [-1,1]:
     f.ring(Vector3(side*.132,.356,-.041),.151,.226,.174,.08,CHARCOAL,5,Vector3(side*.069,0,-.042))
     f.ring(Vector3(side*.14,.357,.02),.083,.15,.092,.08,trim,5,Vector3(side*.051,0,-.03))
   else:f.box(0,.202,.15,.333,.043,.159,CHARCOAL)
   for side in [-1,1]:
    f.barrel(Vector3(side*.165,.11,-.008),Vector3(side*.213,.11,-.008),.088,DARK,9)
    f.barrel(Vector3(side*.212,.11,-.008),Vector3(side*.224,.11,-.008),.057,trim,9)
    f.barrel(Vector3(side*.223,.11,-.008),Vector3(side*.23,.11,-.008),.036,CHARCOAL,9)
    f.rod(Vector3(.162*side,.236,-.086),Vector3(.17*side,.289,.094),.031,trim)
    f.rod(Vector3(.032*side,.084,.2),Vector3(.149*side,.103,.2),.022,STEEL)
   f.barrel(Vector3(0,.26,.147),Vector3(0,.26,.188),.048,DARK)
   f.barrel(Vector3(0,.26,.187),Vector3(0,.26,.203),.032,BRASS)
   f.barrel(Vector3(0,.26,.201),Vector3(0,.26,.211),.022,"bffff4",8)
   for s in [-1,1]:
    f.rod(Vector3(.07*s,.283,-.166),Vector3(.026*s,.329,-.11),.025,trim)
    f.box(.104*s,.095,-.151,.057,.056,.04,CHARCOAL)
   f.box(0,.131,.164,.335,.114,.057,DARK)
   for side in [-1,1]:
    f.rod(Vector3(.015*side,.19,.214),Vector3(.157*side,.211,.201),.023,STEEL)
    f.rod(Vector3(.029*side,.104,.211),Vector3(.058*side,.164,.212),.012,"bffff4")
    f.box(side*.122,.063,.221,.061,.015,.024,trim)
   # Faceted wraparound visor. The lower rim stays dark in direct sunlight.
   var glass=Color(["30c8e6","ffa632","39edaa","ff507a"][int(lens)])
   for s in [-1,1]:
    f.box(.174*s,.114,0,.05,.115,.13,CHARCOAL)
    var a=Vector3(.012*s,.185,.224)
    var b=Vector3(.166*s,.177,.19)
    var c=Vector3(.131*s,.094,.206)
    var d=Vector3(.024*s,.084,.224)
    f.finish=.95
    for j in 3:
     var u=j/3.
     var v=(j+1)/3.
     var edge1=a.lerp(d,u)
     var edge2=b.lerp(c,u)
     var edge3=b.lerp(c,v)
     var edge4=a.lerp(d,v)
     var color=glass if j==1 else glass.darkened(.48 if j==2 else .24)
     if s>0:f.face(edge1,edge4,edge3,edge2,color)
     else:f.face(edge1,edge2,edge3,edge4,color)
    f.finish=0.
    f.rod(a,b,.017,"bffff4")
    f.rod(b,c,.021,CHARCOAL)
    f.rod(c,d,.014,DARK)
    f.rod(Vector3(.055*s,.16,.22),Vector3(.078*s,.122,.22),.012,"bffff4")
    f.rod(Vector3(.149*s,.064,.107),Vector3(.185*s,.144,.115),.035,trim)
   f.ring(Vector3(0,.122,.221),.048,.114,.037,.45,DARK,5)
   f.ring(Vector3(0,.025,.106),.25,.125,.213,.98,CHARCOAL)
   for side in [-1,1]:
    f.barrel(Vector3(side*.085,.023,.158),Vector3(side*.112,.023,.218),.066,DARK,10)
    f.barrel(Vector3(side*.112,.023,.218),Vector3(side*.116,.023,.229),.046,STEEL,10)
    f.barrel(Vector3(side*.116,.023,.229),Vector3(side*.12,.023,.237),.033,CHARCOAL,10)
   for j in range(-1,2):f.box(.029*j,.024,.217,.013,.066,.015,STEEL)
  else:
   f.roundform(Vector3(0,.215,-.022),.308,.244,.308,skin,9)
   for side in [-1,1]:
    f.rod(Vector3(.118*side,.072,.125),Vector3(.077*side,.031,.177),.043,Color(skin).darkened(.22))
    f.box(.071*side,.131,.17,.089,.061,.022,"372731")
   f.ring(Vector3(0,.086,.179),.05,.064,.04,.49,Color(skin).darkened(.35),5)
   f.box(0,.031,.169,.166,.061,.023,"431a27")
   for j in range(-2,3):f.box(j*.029,.047,.189,.018,.027,.015,"ead5ac")
   if k<10 and k%3==1:f.ring(Vector3(0,.267,0),.36,.147,.383,.69,jacket)
   if k<10 and k%3==2 and not big:
    for j in range(-2,3):f.ring(Vector3(j*.065,.307,0),.085,.24-abs(j)*.04,.133,.05,accent,5,Vector3(j*.038,0,0))
 head=f.part(body,Vector3(0,.717,0),key+"H")
 for s in [-1,1]:
  var side=key+str(s)
  if not cached:
   f.ring(Vector3(0,-.147,0),.17,.34,.168,1.29,pants)
   if player:
    f.box(.088*s,-.175,.004,.063,.157,.137,LEATHER)
    f.box(.102*s,-.131,.016,.055,.043,.152,"b36531")
    f.rod(Vector3(-.071*s,-.061,.099),Vector3(.076*s,-.231,.087),.044,DARK,.019)
    f.box(.122*s,-.184,.013,.021,.051,.058,BRASS)
    f.ring(Vector3(0,-.25,0),.198,.033,.191,1,CHARCOAL)
   f.box(0,-.355,.068,.148,.12,.089,CHARCOAL)
   if player or k==7:
    f.ring(Vector3(.0,-.314,.112),.113,.118,.045,.88,STEEL,6)
    f.box(0,-.314,.14,.074,.021,.01,DARK)
   else:
    for j in 2:f.ring(Vector3(0,-.117-.058*j,.0),.226,.032,.207,.93,Color(jacket).darkened(.27),7)
  var hip=f.part(self,Vector3(s*.121,.854,0),side+"leg")
  legs.append(hip)
  if not cached:
   f.ring(Vector3(0,-.158,0),.141,.31,.141,1.25,pants)
   f.ring(Vector3(0,-.309,0),.16,.167,.182,1.12,LEATHER if player else CHARCOAL)
   f.box(0,-.421,.049,.182,.11,.293,DARK)
   f.box(0,-.472,.05,.194,.038,.301,"151b29")
   f.box(0,-.278,.008,.184,.042,.20,"99643d" if player else pants)
   if player:
    for j in 3:f.box(0,-.375+j*.033,.119-j*.014,.12,.018,.032,LEATHER)
    f.box(0,-.431,.189,.145,.072,.042,"344654")
    f.box(0,-.159,-.083,.098,.105,.038,CHARCOAL)
    f.box(.0,-.134,-.108,.076,.019,.016,trim)
    f.ring(Vector3(0,-.114,.085),.127,.176,.061,1.26,"344654",6)
    f.box(0,-.071,.12,.112,.024,.014,trim)
    f.box(0,-.404,-.104,.144,.043,.033,"38515f")
    for t in [-1,1]:
     f.rod(Vector3(.079*t,-.416,.147),Vector3(.093*t,-.348,.042),.022,trim)
   elif k==12 and not big:
    for j in 3:f.ring(Vector3(0,-.087-.066*j,0),.18,.034,.181,.92,"ffbc38",6)
    f.rod(Vector3(0,-.281,-.076),Vector3(0,-.135,-.23),.056,jacket)
   elif k==14 or (big and k>=10):
    f.ring(Vector3(0,-.135,.012),.215,.258,.217,1.27,CHARCOAL,6)
    f.ring(Vector3(0,-.235,.012),.234,.048,.241,1.,accent,6)
  knees.append(f.part(hip,Vector3(0,-.366,0),side+"shin"))
  if not cached:
   f.ring(Vector3(0,-.118,0),.145,.33,.171,1.29,jacket)
   f.ring(Vector3(0,.061,0),.20,.086,.22,.65,jacket)
   f.ring(Vector3(0,-.143,0),.185,.06,.203,1,trim if player else skin)
   if player:
    f.ring(Vector3(0,.019,0),.221,.131,.245,.86,CHARCOAL)
    f.box(.112*s,.01,.0,.025,.063,.126,trim)
    f.box(.13*s,.014,.0,.016,.025,.102,DARK)
    f.box(0,-.035,.121,.124,.021,.024,STEEL)
   elif big or k in [2,14]:
    f.roundform(Vector3(0,-.061,0),.265,.311,.292,skin,7)
  var shoulder=f.part(body,Vector3(s*.306,.54,0),side+"arm")
  arms.append(shoulder)
  if not cached:
   f.ring(Vector3(0,-.124,0),.106,.25,.118,1.27,jacket if player else skin)
   f.ring(Vector3(0,-.218,0),.14,.103,.149,1,LEATHER if player else jacket)
   f.ring(Vector3(0,-.314,.012),.134,.163,.151,.97,DARK if player else skin)
   if player:
    f.box(.0,-.119,.065,.131,.128,.063,CHARCOAL)
    f.box(.0,-.119,.102,.084,.061,.015,"59edff" if s<0 else trim)
    f.ring(Vector3(0,-.218,0),.156,.036,.161,1,STEEL)
    f.box(-.063*s,-.29,.072,.066,.094,.085,DARK)
    for j in 3:f.box(.0,-.355+.032*j,.091,.112,.023,.037,"344654")
   else:
    for j in range(-1,2):
     var a=Vector3(.049*j,-.354,.038)
     f.rod(a,a+Vector3(.011*j,-.089-(1-abs(j))*.042,.023),.037,skin)
    if big or k==7:
     f.ring(Vector3(0,-.145,0),.191,.236,.194,1.21,jacket,8)
     f.ring(Vector3(0,-.23,0),.212,.049,.212,.94,accent,8)
    if k==14 and not big or big and k in [12,13]:
     var metal="467a99" if k==13 else "344654"
     var edge="9cf7ff" if k==13 else "ff8c21"
     f.ring(Vector3(0,-.198,0),.29,.316,.31,.81,metal,6)
     f.ring(Vector3(0,-.251,0),.309,.052,.326,.97,edge,6)
     for j in range(-1,2):
      f.box(.091*j,-.369,.074,.087,.163,.179,metal)
      f.box(.091*j,-.39,.168,.058,.043,.019,edge)
  elbows.append(f.part(shoulder,Vector3(0,-.283,0),side+"elbow"))
 if player:
  if not cached:
   f.rod(Vector3(0,-.039,.013),Vector3(-.076,-.064,-.443),.132,trim,.042)
   f.box(-.065,-.057,-.374,.135,.055,.041,"ffd481")
   for j in range(-1,2):
    f.rod(Vector3(-.077+.044*j,-.063,-.429),Vector3(-.101+.061*j,-.093,-.53+.024*j),.036,trim)
  scarf=f.part(body,Vector3(-.198,.651,-.135),key+"tail")
 else:
  scale=Vector3.ONE*[.96,.9,1.18,.98,1.06,1.03,.66,1.12,1.0,.98,1.01,1.,.94,1.02,1.19][k]
  if k in [2,7,9] or k==14 and not big:scale.x*=1.37
  if not big:
   body.scale=Vector3([.93,.78,1.26,.91,1.02,.75,1.08,1.16,.86,1.12,1.02,.95,.81,.82,1.25][k],1,[1.,.87,1.32,1.13,1.,.89,1.1,1.1,.83,1.22,1.14,1.,.88,.97,1.23][k])
   if k in [1,5,8]:head.scale*=1.15
  if big:
   scale*=1.85
   body.scale=Vector3([1.,1.05,1.,.93,1.18,1.,1.02,1.,1.05,.96,1.03,1.06,1.2,1.16,.99][k],1,1.13)
   if k in [1,4,6]:
    for hand in elbows:hand.scale*=1.28
  mutation(f,k,zone,big)
 f.polished=false
static var canine_data=JSON.parse_string(FileAccess.get_file_as_string("res://dogs.json"))
func dog(f,breed_id):
 f.furry=true
 var id=breed_id%4
 var breed=canine_data.breeds[breed_id-4] if breed_id>=4 else null
 canine=true
 cadence=[14.,11.8,16.4,10.6][id]
 idle_offset=1.41+.83*id
 f.shade(self,1.05,1.48,.06)
 var fur=["cb7331","88929a","d34b23","372a29"][id]
 var key="pet%d"%breed_id
 if breed:fur=breed[1]
 var broad=breed_id in [3,8,10,14,18,31,32,38,40]
 var lean_hound=breed_id in [5,9,12,24,27,30,35,39,42]
 var plume=breed_id in [6,14,15,16,18,20,26,31,32,34,35,36,39,41,43]
 var bib=breed[2] if breed else ("edd5a3" if id<3 else "a3613a")
 var cached=f.meshes.has(key)
 if not cached:
  # A lifted waist makes the shoulders and haunches distinct in profile.
  f.roundform(Vector3(0,.03,-.024),.252 if lean_hound else .286,.26 if lean_hound else .318,.713,fur,10)
  f.roundform(Vector3(0,.013,-.237),.305 if broad else .275,.327,.325,fur,8)
  f.roundform(Vector3(0,.052,.229),.305,.397,.329,fur,9)
  f.roundform(Vector3(0,.023,.326),.198,.283,.182,"ead39a" if id!=3 else "b97b46",7)
  var band=["13878d","58b6dc","ffb435","7cce97"][id]
  f.ring(Vector3(0,.173,.269),.329,.067,.341,1,band)
  f.barrel(Vector3(0,.116,.432),Vector3(0,.116,.475),.05,BRASS,8)
  f.barrel(Vector3(0,.116,.475),Vector3(0,.116,.48),.037,CHARCOAL,8)
  f.box(0,.112,.483,.046,.014,.009,BRASS)
  for s in [-1,1]:f.box(.02*s,.112,.483,.013,.032,.01,BRASS)
  f.ring(Vector3(0,.064,-.041),.318,.251,.337,.91,CHARCOAL)
  for side in [-1,1]:
   f.box(.148*side,.024,-.051,.092,.162,.208,LEATHER)
   f.box(.196*side,.079,-.051,.027,.062,.223,"a55e31")
   f.box(.216*side,.04,-.051,.02,.043,.055,BRASS)
   f.box(.215*side,-.025,-.051,.019,.022,.154,band)
   f.rod(Vector3(.156*side,.097,.054),Vector3(.156*side,.166,.232),.034,CHARCOAL)
   f.box(.164*side,.139,.156,.016,.053,.047,BRASS)
   f.box(.177*side,.139,.156,.013,.024,.028,band)
   f.box(.205*side,.002,-.051,.013,.109,.028,Color(LEATHER).darkened(.26))
   if plume:
    for j in 2:
     f.ring(Vector3(.112*side,-.044+j*.06,-.345),.036,.115,.042,2.3,fur,5,Vector3(.012*side,0,.043))
   for j in 3:
    f.ring(Vector3(.127*side,.079-j*.06,.302),.073,.137,.119,.025,fur if j!=1 else "efd0a4",5,Vector3(side*.063,0,-.048))
   f.rod(Vector3(side*.153,.116,-.165),Vector3(.137*side,.119,.169),.043,band)
  match id:
   0:
    f.barrel(Vector3(-.154,.194,-.055),Vector3(.154,.194,-.055),.071,"d88032",8)
    for s in [-1,1]:f.box(.094*s,.199,-.055,.032,.15,.15,LEATHER)
   1:
    for s in [-1,1]:
     f.rod(Vector3(s*.128,.155,.369),Vector3(0,-.048,.421),.057,band)
     f.ring(Vector3(s*.134,.156,.18),.08,.196,.146,.05,"e7eff4",5,Vector3(s*.074,0,-.09))
   2:
    f.ring(Vector3(0,.064,.416),.043,.193,.033,5.2,band,4)
    f.rod(Vector3(.127,.178,.237),Vector3(.278,.226,-.078),.068,band)
   3:
    f.ring(Vector3(0,.139,.25),.406,.112,.392,.86,CHARCOAL)
    for j in range(-2,3):f.box(j*.069,.143,.449-abs(j)*.021,.041,.068,.039,STEEL)
  if breed:
   for side in [-1,1]:
    f.roundform(Vector3(.103*side,.013,.348),.126,.249,.106,breed[2],7)
    if breed_id in [8,14,15,16,18,20,31,32,35]:
     f.roundform(Vector3(.131*side,.099,.26),.15,.319,.267,breed[2],8)
     for j in 3:
      f.ring(Vector3(.148*side,.08+.045*j,.245),.121,.172,.103,.05,breed[2],5,Vector3(.067*side,0,-.083))
    if breed_id==11:
     for j in 3:f.roundform(Vector3(.124*side,.036*j-.011,.213+.037*j),.078,.068,.066,breed[2],7)
 body=f.part(self,Vector3(0,.435,0),key)
 if not cached:
  f.barrel(Vector3.ZERO,Vector3(0,.126,-.199),.079,fur,8)
  f.barrel(Vector3(0,.119,-.19),Vector3(0,.245,-.315),.084 if id==2 else .056,fur,8)
  if breed_id in [13,15,17,18,19,23,33]:
   f.barrel(Vector3(0,.227,-.301),Vector3(0,.363,-.224),.079,fur,7)
   f.barrel(Vector3(0,.35,-.239),Vector3(0,.336,-.117),.068,breed[2],7)
  elif breed_id==29:
   f.roundform(Vector3(0,.275,-.319),.191,.184,.186,fur,7)
  else:
   f.barrel(Vector3(0,.24,-.305),Vector3(0,.349,-.34),.067 if id==2 else .041,"fff0c3" if id!=3 else DARK,7)
 tail=f.part(body,Vector3(0,.018,-.29),key+"tail")
 if id==3 and breed_id not in [15,19,23]:tail.scale*=.57
 if id==2:tail.scale*=1.29
 if not cached:
  f.roundform(Vector3(0,.002,0),.29,.31,.305,fur,10)
  if breed_id==29:
   for j in range(-1,2):
    f.roundform(Vector3(.087*j,.154-.027*abs(j),0),.15,.163,.226,fur,7)
  if breed_id in [4,6,8,16,20,25,28]:
   f.ring(Vector3(0,.078,.126),.081,.141,.066,.55,breed[2],5,Vector3(0,0,-.046))
  for side in [-1,1]:
   var h=[.163,.209,.23,.086][id]
   if breed and breed[4]!=0:
    var drop=.374 if breed_id==34 else (.31 if breed[4]==1 else .177)
    var flap=bib if breed_id in [11,16,28] else Color(fur).darkened(.24)
    f.roundform(Vector3(.157*side,.135-drop*.45,.005),.103,drop,.181,flap,8)
    f.ring(Vector3(.155*side,.094,.047),.092,.101,.103,.59,fur,6,Vector3(-.051*side,0,-.043))
    if plume:
     for j in 2:
      f.ring(Vector3(.181*side,.192-drop,.049-j*.074),.01,.134,.02,4.6,flap,5,Vector3(.013*side,.0,.02))
   else:
    if breed:h=.227 if breed_id in [5,23,25] else .172
    f.ring(Vector3(side*.102,.12+h*.31,0),.13,h,.128,.075,fur if breed or id<3 else DARK,5,Vector3(side*.031,0,-.011))
    f.ring(Vector3(side*.11,.12+h*.27,.048),.092,h*.83,.077,.054,"593839",5,Vector3(side*.029,0,-.025))
   if breed:
    f.roundform(Vector3(.044*side,.077,.115),.088,.155,.073,breed[2],7)
    if breed_id in [5,9,13,17,18]:f.roundform(Vector3(.08*side,.051,.116),.121,.091,.061,breed[2],7)
   var cheeks=bib
   f.roundform(Vector3(side*.077,-.021,.107),.123,.131,.105,cheeks,6)
   if breed_id==22:
    f.ring(Vector3(side*.058,-.08,.171),.059,.131,.076,1.68,cheeks,5)
    f.rod(Vector3(side*.03,.09,.148),Vector3(side*.129,.105,.109),.043,cheeks)
   var brow=bib if breed_id in [5,9,24,32,33] else Color(fur).lightened(.37)
   f.rod(Vector3(side*.047,.088,.151),Vector3(side*.106,.078,.128),.023,brow,.024)
   f.roundform(Vector3(.078*side,.038,.147),.056,.064,.043,"101925",8)
   var ice=breed_id in [1,17,33] or (breed_id==16 and side>0)
   f.barrel(Vector3(.078*side,.034,.162),Vector3(.078*side,.034,.17),.019,"60cede" if ice else "c47c36",8)
   f.barrel(Vector3(.077*side,.039,.17),Vector3(.077*side,.039,.173),.013,"100f1c",7)
   f.box(side*.07,.05,.175,.012,.012,.006,"efffff")
  var nose=.295 if lean_hound else (.223 if broad else .26)
  var width=.192 if broad else (.137 if lean_hound else .161)
  f.roundform(Vector3(0,-.041,(nose+.069)*.5),width,.115,nose-.048,bib,8)
  f.roundform(Vector3(0,-.092,nose-.058),width*.81,.062,.13,bib,7)
  f.roundform(Vector3(0,-.08,nose-.034),width*.88,.033,.111,"452332",7)
  f.ring(Vector3(0,-.015,nose),.064,.061,.058,1.48,DARK,8,Vector3(0,0,-.013))
  for s in [-1,1]:
   f.roundform(Vector3(.031*s,-.052,nose-.024),width*.54,.059,.087,bib,6)
   f.box(.024*s,-.012,nose+.029,.017,.012,.009,"0f111c")
  if id in [0,2]:
   f.roundform(Vector3(.009,-.104,nose+.009),.059,.072,.032,"ef7272",7)
   f.box(.009,-.102,nose+.025,.005,.03,.004,"c94d55")
 head=f.part(body,Vector3(0,.272,.345),key+"H")
 for i in 4:
  var limb_key=key+("L" if i<2 else "R")
  if not f.meshes.has(limb_key):
   if i<2:
    f.ring(Vector3(0,-.217,0),.062,.286,.071,1.51,fur,7,Vector3(0,0,-.022))
    f.roundform(Vector3(0,-.049,0),.123,.249,.169,fur,7)
   else:
    # The stifle points forward, the hock behind it, and the toes stay under the hip.
    f.roundform(Vector3(0,-.052,.017),.136,.265,.198,fur,8)
    f.ring(Vector3(0,-.179,-.052),.073,.148,.082,1.31,fur,7,Vector3(0,0,.1))
    f.ring(Vector3(0,-.285,0),.059,.135,.069,1.24,fur,6,Vector3(0,0,-.057))
   var socks=breed[2] if breed else ("f4d8ae" if id!=3 else "a06843")
   f.ring(Vector3(0,-.313,0),.08,.081,.086,1.12,socks,6)
   f.roundform(Vector3(0,-.371,.031),.112,.091,.161,socks,7)
   for j in [-1,1]:f.box(.017*j,-.38,.106,.006,.029,.009,Color(socks).darkened(.38))
   if breed_id==29:f.roundform(Vector3(0,-.271,0),.134,.125,.126,fur,6)
  legs.append(f.part(self,Vector3(.102 if i%2 else -.102,.414,.241 if i<2 else -.241),limb_key))
 f.furry=false
 pet_type=id
 scale=Vector3.ONE*[1.04,1.27,.85,1.19][id]
 if breed:
  scale=Vector3.ONE*breed[3]
  if breed_id in [8,10,14,18,31,32,38,40]:body.scale.x=1.23
  if breed_id in [9,12]:body.scale.x=.78
  if breed_id==25:
   scale.y*=.77
   head.scale.y=1.25
   body.scale.z=1.14
func pose(dt,direction,moving,time):
 if fall>0:
  fall+=dt
  var impact=smoothstep(0.,.46,fall)
  rotation.x=-1.53*impact+.074*sin(31.*maxf(0.,fall-.46))*exp(-13.*maxf(0.,fall-.46))
  rotation.z=impact*.25*sin(idle_offset)
  for j in arms.size():
   arms[j].rotation.z=lerpf(arms[j].rotation.z,(-1 if j==0 else 1)*.83,impact)
   knees[j].rotation.x=.56*(1-impact)
  position.y=-max(0,fall-.64)
  if fall>1.2:queue_free()
  return
 var turn=0.
 if direction.length()>.01:
  turn=angle_difference(rotation.y,atan2(direction.x,direction.y))
  rotation.y+=turn*(1.-exp(-dt*(9. if elite else 16.)))
 lean=lerpf(lean,clampf(turn,-1,1)*walk,1.-exp(-dt*10))
 pickup=maxf(0.,pickup-dt)
 var scoop=sin(pickup*PI/.46)*(1.-walk*.75)
 walk=move_toward(walk,1 if moving else 0,dt*8)
 phase+=dt*cadence*(.64+.36*walk)
 swing=max(0,swing-dt)
 hit=max(0,hit-dt)
 var wave=sin(phase)*walk
 var step=cos(phase)*walk
 var cycle=1.-clampf(swing/.32,0,1)
 var strike=smoothstep(.04,.39,cycle)*(1.-smoothstep(.39,1.,cycle))
 var windup=sin(minf(1.,cycle/.28)*PI)*.19
 var t=time+idle_offset
 var breath=sin(t*2.47)
 var glance=sin(t*1.27)*(.11+.12*sin(t*.52))*(1.-walk)
 head.rotation.y=glance
 if canine:
  # Opposite paws advance together. Wag speed changes without a phase jump.
  wag+=dt*(4.6+walk*5.8)
  for i in 4:
   var side=1. if i==0 or i==3 else -1.
   var lift=max(0.,-step*side)
   legs[i].rotation.x=wave*side*.56
   legs[i].position.y=.414+.065*lift-.042*wave*wave
  body.position.y=.435+.026*step*step+.008*breath-.042*strike
  body.position.z=.095*strike
  body.rotation.x=.053*step+.32*strike
  body.rotation.z=.037*wave-.18*lean
  body.position.y+=.075*strike+.019*absf(wave)
  for j in 4:legs[j].rotation.x+=.36*strike*(1 if j<2 else -1)
  tail.rotation.y=sin(wag)*(.49+.22*walk)
  tail.rotation.x=.137*sin(wag*.5)+.12*walk
  var curious=1.-walk
  head.rotation.z=.178*sin(t*1.75)*curious+.14*lean
  head.rotation.y=glance*1.52
  head.rotation.x=.39*strike+.078*wave+.11*sin(t*2.23)*curious
  return
 var player=kind==-1
 var crawler=kind==6 and not elite
 var sway=.035*wave+.014*sin(t*1.65)*(1.-walk)-.14*lean+.075*hit
 var tilt=rest_tilt+(.15 if player else .068)*walk+strike*.19-hit*2.8
 tilt+=.019*breath+.032*step+.49*rush+.68*scoop-windup
 var twist=-wave*.148+strike*.57-windup*1.4+.18*scoop
 body.rotation=Vector3(tilt,twist,sway if player else sway*1.85)
 head.rotation.x=-tilt*(.78 if crawler else .56)+.029*sin(t*2.16)
 head.rotation.y-=twist*.63
 head.rotation.z=-sway+(.0 if player else .075*sin(t*2.05))
 if kind==0 and not elite:head.rotation.z-=.19
 if kind==13 and not elite:head.rotation.z=.17*sin(t*3.7)+.1*wave
 if scarf:
  scarf.rotation.x=rush*.63+.085+.074*sin(t*7.)+walk*.32+.128*step
  scarf.rotation.y=.12*sin(t*4.)+wave*.23
 var hip_height=0.
 for i in 2:
  var s=-1. if i==0 else 1.
  var lift=max(0.,-step*s)
  var stride=.54 if player else (.35 if elite else .46)
  var thigh=s*wave*stride-.047-lift*.37
  var knee=.09+lift*(1.02 if player else .86)
  if player:
   thigh-=.41*scoop+.28*rush
   knee+=.92*scoop+.63*rush
  if crawler:
   thigh=.74+wave*s*.35
   knee=.31
  legs[i].rotation.x=thigh
  knees[i].rotation.x=knee
  # Follow the planted sole through heel and toe contact.
  var shin=thigh+knee
  var reach=.366*cos(thigh)+.491*cos(shin)+sin(shin)*(.20 if shin>0 else -.10)
  hip_height=max(hip_height,reach-.12*lift)
  arms[i].rotation.z=s*(.146+.071*walk+.025*breath+.116*strike)
  var arm_pitch=-.17-s*wave*.59 if player else -1.31-s*wave*.19
  var bend=-.39-.47*walk if player else -.2
  if not player:
   arm_pitch+=.78 if elite else REACH[kind]
   bend-=.51 if elite else BEND[kind]
   if not elite:
    if kind==0 and i==1:arm_pitch+=.65
    if kind in [1,12]:arm_pitch-=s*wave*.56
    if kind==11:arms[i].rotation.z=s*(.67+.19*breath)
    if kind==5:arms[i].rotation.z=s*(.99+breath*.132)
    if crawler:arm_pitch=-.95-s*wave*.31
   elif kind==14:arms[i].rotation.z=s*(1.15+.12*breath-.28*strike)
  if player:
   arm_pitch+=rush*.78-scoop*(1.32 if i==0 else .46)+windup
   bend+=scoop*.21
  arms[i].rotation.x=arm_pitch+.037*breath-strike*(1.09 if i==0 else .26)
  elbows[i].rotation.x=bend+.22*strike+.047*s*step-.048*breath
 if crawler:hip_height=.59
 legs[0].position.y=hip_height
 legs[1].position.y=hip_height
 body.position.x=.022*wave-.045*lean
 body.position.y=hip_height-.004+.011*breath-.026*strike

var gear_state=-1
var gear=[]
func equipment(f,bag):
 var state=int(bag.get("Броня",0)>0)+2*int(bag.get("Шлем",0)>0)+4*int(bag.get("Сапоги",0)>0)
 for j in 3:
  if bag.get(["Термокуртка","Защитный костюм","Экзокаркас"][j],0)>0:state|=8<<j
 if state==gear_state:return
 gear_state=state
 for m in gear:m.queue_free()
 gear.clear()
 if state&1:
  for s in [-1,1]:
   f.ring(Vector3(.305*s,.585,0),.268,.15,.288,.81,STEEL)
   f.box(.305*s,.548,0,.261,.041,.25,CHARCOAL)
  f.box(0,.388,.192,.349,.287,.071,"38515f")
  for j in range(-1,2):
   f.box(.104*j,.39,.237,.09,.217,.031,CHARCOAL)
   f.box(.104*j,.436,.256,.072,.054,.013,STEEL if j!=0 else BRASS)
  for side in [-1,1]:
   f.box(.3*side,.604,.141,.134,.034,.024,BRASS)
   f.rod(Vector3(.035*side,.491,.264),Vector3(.178*side,.553,.211),.043,STEEL)
   f.rod(Vector3(.031*side,.312,.268),Vector3(.15*side,.354,.26),.026,"64737a")
   f.box(side*.171,.418,.229,.018,.141,.036,LEATHER)
  gear.append(f.part(body))
 if state&2:
  f.ring(Vector3(0,.261,-.02),.436,.165,.449,.89,STEEL)
  f.ring(Vector3(0,.375,-.02),.397,.107,.41,.47,CHARCOAL)
  f.box(0,.195,.161,.429,.045,.166,DARK)
  f.box(0,.283,.21,.106,.049,.053,BRASS)
  for side in [-1,1]:
   f.rod(Vector3(.11*side,.397,-.141),Vector3(.11*side,.397,.125),.036,STEEL)
   for j in 3:f.box(side*.211,.269,-.119+j*.067,.035,.081,.027,DARK)
  f.box(0,.275,-.239,.139,.044,.033,"59edff")
  f.barrel(Vector3(0,.282,.233),Vector3(0,.282,.26),.049,CHARCOAL,8)
  f.barrel(Vector3(0,.282,.26),Vector3(0,.282,.271),.03,"bffff4",8)
  for side in [-1,1]:
   f.rod(Vector3(.162*side,.317,-.135),Vector3(.162*side,.317,.135),.026,BRASS)
   f.rod(Vector3(.071*side,.344,.165),Vector3(.098*side,.414,.055),.029,"98acaa")
  gear.append(f.part(head))
 if state&4:
  for leg in knees:
   f.ring(Vector3(0,-.21,0),.222,.242,.229,.93,CHARCOAL)
   f.box(0,-.153,.098,.145,.156,.063,STEEL)
   gear.append(f.part(leg))
 if state&8:
  for j in 3:
   f.ring(Vector3(0,.18+j*.106,0),.549+j*.028,.103,.405,1.035,"853729" if j==0 else "b64829",10)
  for j in 13:
   var a=TAU*j/13
   f.roundform(Vector3(.285*cos(a),.65+.034*cos(a*2),.225*sin(a)),.195,.167,.157,"e4cda1" if j%2 else "fff3ce",7)
  gear.append(f.part(body))
 if state&16:
  for side in [-1,1]:
   f.ring(Vector3(.276*side,.353,-.254),.143,.46,.148,.98,"db9422",9)
   for y in [.21,.47]:f.ring(Vector3(.276*side,y,-.254),.154,.043,.16,1,CHARCOAL)
   f.rod(Vector3(.28*side,.57,-.24),Vector3(.268*side,.67,.142),.066,DARK)
   f.rod(Vector3(.268*side,.67,.142),Vector3(.154*side,.706,.235),.056,"edb434")
  gear.append(f.part(body))
  f.ring(Vector3(0,.185,-.05),.505,.337,.42,.84,"e5a42d",10)
  f.box(0,.197,.225,.398,.035,.033,"ffbc38")
  gear.append(f.part(head))
 if state&32:
  for side in [-1,1]:
   for j in 3:
    f.ring(Vector3(side*(.34+.02*j),.648-j*.064,0),.311,.084,.423,.86,"344654" if j!=1 else "59edff",8)
   f.rod(Vector3(.325*side,.169,-.217),Vector3(.407*side,.622,-.18),.096,STEEL)
   f.rod(Vector3(.11*side,.314,.236),Vector3(.291*side,.586,.237),.069,CHARCOAL)
  f.barrel(Vector3(0,.388,.222),Vector3(0,.388,.283),.106,DARK,8)
  f.barrel(Vector3(0,.388,.283),Vector3(0,.388,.297),.071,"59edff",8)
  f.barrel(Vector3(0,.388,.297),Vector3(0,.388,.305),.049,"273c48",6)
  f.barrel(Vector3(0,.388,.305),Vector3(0,.388,.311),.026,"bffff4",6)
  for side in [-1,1]:
   f.rod(Vector3(.138*side,.295,.255),Vector3(.28*side,.455,.202),.052,"38515f")
   for j in 3:
    f.box(.364*side,.662-j*.062,.199,.083,.027,.034,"e9af47" if j==0 else "98acaa")
  gear.append(f.part(body))
# The same five IDs describe a field role or the regional boss.
# Build the silhouette into the torso and skull surfaces only once.
func mantle(f,k,big):
 if not big:
  match k:
   10:
    f.roundform(Vector3(0,.516,-.322),.635,.691,.54,"214434",8)
    f.roundform(Vector3(0,.555,-.416),.554,.619,.485,"7cfeaa",7)
    for j in 3:f.ring(Vector3(0,.429+.126*j,-.389),.596,.034,.535,.99,"377552",7)
    for s in [-1,1]:
     f.rod(Vector3(.168*s,.79,-.414),Vector3(.24*s,.539,.106),.084,"397056")
     f.roundform(Vector3(.215*s,.679,-.112),.174,.267,.186,"7cfeaa",6)
    f.box(0,.422,.21,.206,.057,.031,"7cfeaa")
    f.box(0,.422,.209,.057,.203,.032,"7cfeaa")
   11:
    for s in [-1,1]:
     var root=Vector3(.212*s,.575,-.159)
     for j in 3:
      var tip=Vector3((.399+.136*j)*s,1.-.125*j,-.289)
      f.rod(root,tip,.071,"235981")
      f.ring(tip,.111,.192,.122,.04,"59edff",5,Vector3(-s*.067,0,.06))
     f.rod(Vector3(.22*s,.55,.158),Vector3(0,.223,.19),.052,"59edff")
   12:
    for s in [-1,1]:
     for j in 3:
      f.rod(Vector3(.04*s,.222+.102*j,.201),Vector3(.214*s,.308+.102*j,.158),.041,"ffbc38")
      f.rod(Vector3(.187*s,.591-.072*j,-.08),Vector3(.314*s,.791-.109*j,-.552),.05,"db6b1b")
   13:
    for s in [-1,1]:
     for j in 4:
      f.rod(Vector3(.221*s,.531-.083*j,.117),Vector3(.056*s,.451-.074*j,.191),.052,"dcb7a6")
     f.roundform(Vector3(.244*s,.611,-.155),.241,.387,.265,"a13262",7)
    f.ring(Vector3(0,.37,.192),.101,.362,.106,1.2,"ff4f7c",6)
   14:
    for s in [-1,1]:
     f.box(s*.301,.551,0,.354,.322,.442,"344654")
     f.box(s*.301,.572,.216,.298,.077,.056,"ff8c21")
     f.box(s*.305,.707,-.02,.31,.074,.344,"64737a")
  return
 match k:
  10:
   for s in [-1,1]:
    for j in 4:
     var b=Vector3((.138+.113*j)*s,.596-.035*j,-.106)
     f.ring(b,.227,.555-.06*j,.422,.09,"385634" if j%2 else "598040",5,Vector3(.164*s,0,-.083))
     f.rod(Vector3(.132*s,.62,.224),Vector3((.112+.092*j)*s,.145+.044*j,.292),.067,"604531")
     f.ring(Vector3((.112+.092*j)*s,.185+.044*j,.292),.03,.133,.04,2.1,"d1ff47",5)
  11:
   for s in [-1,1]:
    var root=Vector3(.161*s,.566,-.201)
    var prev=Vector3(.203*s,1.109,-.162)
    for j in 5:
     var tip=Vector3((.473+.565*sin(.69*j))*s,1.193-.276*j,-.218-.069*j)
     f.face(root,prev,tip,root,"168983" if j%2 else "246269")
     f.rod(root,tip,.036,"49fbc8")
     f.rod(prev,tip,.029,"417f6c")
     prev=tip
     var a=Vector3(s*(.17+.072*j),.579,.211)
     var b=a+Vector3(.087*s,-.243,.09)
     f.rod(a,b,.065,"1e524b")
     f.rod(b,b+Vector3(-.078*s,-.176-.084*(j%2),-.041),.044,"64ac71")
  12:
   for s in [-1,1]:
    for j in 3:
     var x=s*(.367+.066*j)
     f.box(x,.479+.132*j,-.017,.393,.132,.551,"344654")
     f.box(x,.51+.132*j,.267,.317,.042,.034,"ff8c21")
     f.rod(Vector3(.086*s,.245+j*.102,.284),Vector3(.386*s,.354+j*.102,.317),.076,"944928")
    f.ring(Vector3(.446*s,.91,-.181),.238,.429,.243,1.29,CHARCOAL,6)
    f.ring(Vector3(.446*s,1.112,-.181),.322,.056,.319,1.07,"ed7223",6)
    f.ring(Vector3(.446*s,1.149,-.181),.231,.047,.215,.91,"ffbc38",6)
  13:
   for s in [-1,1]:
    for j in 4:
     var root=Vector3((.23+.06*j)*s,.913-.164*j,-.216)
     var shift=Vector3((.15+.121*j)*s,0,-.095)
     f.ring(root,.261,.769-.119*j,.272,.62,"538bce" if j%2 else "bce8ff",5,shift)
     f.ring(root+shift+Vector3.UP*(.461-.0595*j),.16,.155,.17,.04,"9cf7ff",5,shift*.19)
     f.rod(Vector3(.152*s,.638-.073*j,.269),Vector3((.29+.116*j)*s,.562-.092*j,.278),.062,"dffaff")
  14:
   var hub=Vector3(0,.914,-.302)
   for j in 20:
    var a=Vector3.RIGHT.rotated(Vector3.BACK,TAU*j/20)
    var b=Vector3.RIGHT.rotated(Vector3.BACK,TAU*(j+1)/20)
    f.rod(hub+a*.68,hub+b*.68,.144,"191327")
    f.rod(hub+a*.763,hub+b*.763,.033,"ff4f7c")
    if j%2==0:
     f.rod(hub+a*.779,hub+a*.852,.058,"ffbc38")
   for s in [-1,1]:
    for j in 4:
     f.rod(Vector3(.234*s,.549,.139),Vector3((.203+.122*j)*s,-.469+.14*j,-.196),.119,"391e34" if j%2 else "27172c")
func crown(f,k,big):
 if not big:
  match k:
   10:
    f.ring(Vector3(0,.268,0),.414,.165,.429,.83,"397056",7)
    f.box(0,.117,.209,.27,.05,.029,"7cfeaa")
   11:
    for s in [-1,1]:
     f.ring(Vector3(.115*s,.323,0),.132,.315,.162,.08,"59edff",5,Vector3(.092*s,0,-.194))
   12:
    f.box(0,.121,.188,.321,.069,.033,CHARCOAL)
    f.box(0,.135,.213,.249,.028,.038,"ffbc38")
    for j in 3:f.ring(Vector3(0,.322,-.115*j),.101,.212,.142,.04,"ffbc38",5,Vector3(0,0,-.214))
   13:
    f.barrel(Vector3(0,.059,.12),Vector3(0,-.083,.376),.091,"723249",7)
    f.barrel(Vector3(0,-.076,.364),Vector3(0,-.101,.401),.113,"ff4f7c",7)
    f.barrel(Vector3(0,-.101,.401),Vector3(0,-.105,.41),.075,"351629",7)
   14:
    f.ring(Vector3(0,.263,0),.425,.171,.409,.81,"344654",6)
    f.box(0,.021,.167,.293,.167,.133,CHARCOAL)
    for j in range(-2,3):f.box(.05*j,.024,.239,.021,.097,.026,"ff8c21")
  return
 match k:
  10:
   f.ring(Vector3(0,.124,.128),.145,.367,.232,2.16,"e8d8af",6)
   for s in [-1,1]:
    var fork=Vector3(s*.34,.403,-.076)
    var end=Vector3(s*.722,.566,-.12)
    f.rod(Vector3(.087*s,.23,0),fork,.109,"8b633a")
    f.rod(fork,end,.088,"dcb783")
    for j in 3:
     var tip=fork.lerp(end,j*.5)
     f.ring(tip+Vector3.UP*.074,.097,.226,.089,.04,"f8e595",5,Vector3(s*(j-.9)*.092,0,.083))
    f.rod(Vector3(.018*s,.098,.251),Vector3(.129*s,.143,.244),.041,"395333")
    f.box(.077*s,.119,.269,.055,.024,.016,"d1ff47")
  11:
   for s in [-1,1]:
    for j in 3:
     f.ring(Vector3(.134*s,.175+.072*j,0),.101,.169,.249,.05,"49fbc8" if j==1 else "278978",5,Vector3(.237*s,0,-.134))
    f.roundform(Vector3(.134*s,.171,.141),.141,.141,.149,"49fbc8",6)
    f.box(.134*s,.171,.217,.026,.078,.016,CHARCOAL)
   f.ring(Vector3(0,.362,0),.116,.389,.282,.08,"49fbc8",5,Vector3(0,0,-.268))
  12:
   f.box(0,.196,.026,.427,.361,.433,"344654")
   f.box(0,.154,.25,.346,.143,.044,CHARCOAL)
   for j in range(-2,3):f.box(.057*j,.155,.277,.033,.107,.029,"ffbc38")
   f.box(0,.284,.257,.477,.088,.141,"bb572e")
  13:
   f.ring(Vector3(0,.186,0),.476,.402,.47,.56,"386b9e",6)
   f.ring(Vector3(0,.211,.211),.193,.422,.172,.05,"bce8ff",5,Vector3(0,0,.115))
   for s in [-1,1]:
    f.rod(Vector3(.059*s,.131,.241),Vector3(.194*s,.184,.164),.037,"9cf7ff")
    f.ring(Vector3(.134*s,.306,-.062),.197,.583,.208,.05,"83e2ff",5,Vector3(.186*s,0,-.139))
  14:
   f.roundform(Vector3(0,.161,.049),.584,.603,.554,"181527",10)
   var eye=Vector3(0,.155,.335)
   for s in [-1,1]:
    f.rod(eye+Vector3(.212*s,0,-.074),eye+Vector3(0,.108,0),.035,"ff4f7c")
    f.rod(eye+Vector3(.212*s,0,-.074),eye-Vector3(0,.108,0),.035,"ff4f7c")
   f.roundform(eye,.07,.16,.063,"ffbc38",7)
func mutation(f,k,z,big):
 var key="strain%d_%d_%d"%[k,z,int(big)]
 var glow=["d1ff47","49fbc8","ff8c21","83e2ff","ff4836"][z]
 var base=["395333","1e524b","883523","27577e","391e34"][z]
 if not f.meshes.has(key):
  for side in [-1,1]:
   for j in 3:
    f.rod(Vector3(.08*side,.29+j*.072,.185),Vector3(.203*side,.32+j*.075,.111),.031,base)
   match k:
    0:
     f.rod(Vector3(.19*side,.54,.147),Vector3(.115*side,.105,.174),.046,base)
    1,4:
     for j in 2:f.ring(Vector3(.23*side,.52+j*.088,-.175),.121,.231,.153,.04,glow,5,Vector3(.19*side,0,-.29))
    2,7:
     f.ring(Vector3(.298*side,.6,.01),.344,.209,.408,.81,base,7)
     f.box(.306*side,.599,.211,.19,.044,.03,glow)
    5:
     f.rod(Vector3(.175*side,.544,.09),Vector3(.27*side,.81,.15),.09,base)
    6:
     f.rod(Vector3(.18*side,.314,.125),Vector3(.42*side,.157,.35),.037,glow)
    8:
     f.ring(Vector3(.206*side,.638,-.089),.228,.347,.241,.018,base,5,Vector3(.13*side,0,-.12))
   if big:
    for j in 3:
     f.ring(Vector3(side*(.32+.047*j),.59-j*.092,-.014),.369,.132,.463,.74,base if j!=1 else glow,7)
  if k>=10:mantle(f,k,big)
  # Ridge and heart geometry remain attached to the animated torso.
  for j in 4:
   var center=Vector3(.037*sin(k+j),.228+.12*j,-.19)
   f.ring(center,.102+.017*j,.127+.022*j,.133,.045,base,5,Vector3(0,.032,-.085-.024*(k%3)))
  if big:
   f.barrel(Vector3(0,.412,.165),Vector3(0,.412,.257),.142,base,8)
   f.barrel(Vector3(0,.412,.258),Vector3(0,.412,.27),.098,glow,6)
   for j in 6:
    var a=TAU*j/6
    var v=Vector3(cos(a),sin(a),0)
    f.rod(Vector3(0,.412,.277)+v*.051,Vector3(0,.412,.277)+v*.141,.028,base)
  for j in z+1:
   f.ring(Vector3(.21,.54-j*.05,.198),.05,.038,.054,1,glow,5)
  for s in [-1,1]:
   match z:
    0:
     f.rod(Vector3(s*.19,.52,-.093),Vector3(s*.32,.82,-.18),.038,base)
     f.ring(Vector3(s*.32,.799,-.17),.088,.147,.066,.09,glow,5,Vector3(s*.057,0,0))
    1:
     for a in 3:f.ring(Vector3(.29*s,.52+a*.057,.05),.179-a*.019,.075,.21,.91,base if a%2 else glow,6)
    2:
     f.box(.294*s,.599,0,.183,.18,.253,base)
     f.box(.316*s,.61,.116,.112,.044,.041,glow)
    3:
     for i in 3:f.ring(Vector3(s*(.16+i*.062),.712-i*.044,0),.108,.25,.15,.02,"bfebff",5,Vector3(.08*s,0,-.086))
    4:
     f.rod(Vector3(s*.21,.57,.176),Vector3(s*.048,.32,.198),.042,glow)
     f.ring(Vector3(.31*s,.63,0),.124,.25,.19,.018,base,5,Vector3(.24*s,0,-.03))
   if big:
    f.ring(Vector3(s*.29,.52,.02),.38,.285,.44,1.23,base,6)
    f.box(s*.31,.54,.245,.245,.055,.035,glow)
    match k:
     0:
      for j in 3:
       var a=Vector3(s*(.28+j*.13),.65,-.102)
       var b=a+Vector3(.14*s,.51-j*.134,-.18)
       f.rod(a,b,.103,"604531")
       f.ring(b,.153,.211,.13,.07,glow,5)
       f.rod(a.lerp(b,.53),b+Vector3(-s*.133,.05,.083),.045,base)
     1:
      f.barrel(Vector3(s*.35,.62,-.274),Vector3(s*.54,.782,.162),.186,"72513b")
      f.barrel(Vector3(s*.54,.782,.162),Vector3(s*.55,.791,.185),.135,"c29157")
      f.barrel(Vector3(s*.55,.791,.185),Vector3(s*.56,.798,.201),.071,base)
      for j in 4:f.rod(Vector3(s*(.18+.114*j),.495,.224),Vector3(s*(.24+.119*j),.191,.299),.047,base)
     2:
      for j in 5:
       var orb=Vector3(s*(.32+.132*sin(j*2.1)),.708+.096*j,-.21+.16*cos(j*2.4))
       f.roundform(orb,.276,.257,.261,base if j%2 else glow,7)
     3:
      for j in 3:
       var a=Vector3(s*.205,.53,-.2)
       var b=Vector3(s*(.66+.09*j),1.26-j*.353,-.46)
       var c=Vector3(s*.397,.56-j*.12,-.36)
       f.face(a,b,c,a,"398c79")
       f.rod(a,b,.054,base)
       f.rod(b,c,.036,glow)
     4:
      for j in 3:
       f.box(s*.427,.71-j*.155,.124,.39,.132,.583,"344654" if j%2 else "bf5c27")
       f.rod(Vector3(s*.28,.763-j*.155,.43),Vector3(s*.373,.656-j*.155,.43),.044,"f9ad32")
      f.box(s*.491,.92,-.145,.124,.436,.144,CHARCOAL)
     5:
      for j in 2:
       var x=s*(.297+.152*j)
       f.ring(Vector3(x,.833-j*.116,-.219),.15,.76,.163,1,CHARCOAL,9)
       f.ring(Vector3(x,1.18-j*.116,-.219),.182,.069,.183,1,glow,9)
       f.ring(Vector3(x,1.29-j*.116,-.219),.129,.206,.139,.044,"ffbc38",5)
      for j in 4:f.box(s*.184,.213+j*.086,.222,.14,.042,.056,glow)
     6:
      for j in 5:
       f.ring(Vector3(s*(.23+.079*j),.639,-.072),.189,.441,.313,.42,"d9edf2",7,Vector3(s*.122,-.073*j,-.07))
      f.rod(Vector3(.379*s,.751,.042),Vector3(.58*s,.99,.13),.086,"e7fcff")
     7:
      for j in 4:
       f.ring(Vector3(s*(.247+.076*j),.72-j*.063,-.117),.185,.586,.207,.04,"bce8ff" if j%2 else glow,5,Vector3(s*.084*j,0,-.164))
      f.box(.178*s,.37,.17,.034,.524,.051,BRASS)
     8:
      for j in 3:
       var a=Vector3(.229*s,.51,-.212)
       var b=Vector3((.48+.115*j)*s,.81+.218*j,-.252)
       f.rod(a,b,.105,CHARCOAL)
       f.rod(b,b+Vector3(s*(.23-.154*j),.077,.201),.047,glow)
       f.roundform(b,.121,.119,.133,base,6)
     9:
      for j in 5:
       var a=Vector3(.0,.798,-.291)
       var t=Vector3(s*cos(j*.322),sin(j*.322),0)
       f.rod(a+t*.492,a+t*.657,.099,CHARCOAL)
       f.rod(a+t*.657,a+t*.737,.069,glow)
      for j in 4:f.rod(Vector3(s*.053,.17+j*.111,.223),Vector3(s*.248,.238+j*.114,.192),.046,glow)
   elif k==1:f.rod(Vector3(s*.26,.52,.105),Vector3(s*.5,.32,-.157),.056,glow)
   elif k==3 or k==9:
    for i in 3:f.ring(Vector3(s*(.128+i*.034),.23+i*.124,.16),.153,.16,.178,.71,glow if i==1 else base)
   elif k==7:f.box(.165*s,.384,.195,.195,.34,.094,base)
  # A biome-specific silhouette at shoulder height reads from the field camera.
  # Keep the growth on a single side so the surviving human outline stays visible.
  var flank=1 if k%2 else -1
  var root=Vector3(flank*.219,.55,-.135)
  if big:
   # Framed heart with a bright centre instead of an occluding flat cap.
   var core=Vector3(0,.412,.32)
   f.barrel(core-Vector3.BACK*.051,core,.167,CHARCOAL,8)
   f.barrel(core,core+Vector3.BACK*.019,.136,glow,8)
   f.barrel(core+Vector3.BACK*.019,core+Vector3.BACK*.028,.102,base,8)
   f.roundform(core+Vector3.BACK*.037,.112,.163,.113,glow,5)
   for side in [-1,1]:
    var joint=Vector3(side*.163,.36,.31)
    f.rod(joint,joint+Vector3(side*.128,.18,.003),.051,STEEL if z==2 else base)
    # Split hanging plates; bevel the two sides with a lighter rim.
    var top=Vector3(side*.104,.18,.175)
    var lip=Vector3(side*.208,.178,.131)
    var tip=Vector3(side*(.18+.025*(k%3)),-.177-.052*((k+side+1)%3),.15)
    f.face(top,lip,tip,top,base)
    f.rod(lip,tip,.024,glow)
  else:
   match z:
    0:
     # Shelf fungi with contrasting fertile undersides.
     for j in 2:
      var cap_pos=root+Vector3(flank*(.091+.117*j),.133-.099*j,-.064)
      f.rod(root,cap_pos,.071,"6a512b")
      f.ring(cap_pos,.303-.08*j,.048,.261,.91,glow,7)
      f.ring(cap_pos+Vector3.UP*.057,.296-.08*j,.075,.246,.42,"6e8b3d",7)
    1:
     # Thin ribbed gill fan.
     var last=root+Vector3(flank*.037,.421,-.155)
     for j in 3:
      var edge=root+Vector3(flank*(.18+.097*j),.336-.187*j,-.254)
      f.face(root,last,edge,root,"28847b" if j%2 else "185045")
      f.rod(root,edge,.031,glow)
      last=edge
    2:
     var vent=root+Vector3(flank*.101,.068,-.056)
     f.ring(vent,.232,.33,.245,.83,"43525a",6)
     f.ring(vent+Vector3.UP*.172,.224,.053,.233,1.,glow,6)
     f.ring(vent+Vector3.UP*.219,.154,.083,.164,.8,CHARCOAL,6)
    3:
     for j in 2:
      f.ring(root+Vector3(flank*.031,.123-j*.069,0),.172,.432-j*.163,.191,.06,"689ac7" if j else "dffaff",5,Vector3(flank*(.11+.144*j),0,-.195))
    4:
     var bend=root+Vector3(flank*.251,.167,-.094)
     var claw=bend+Vector3(-flank*.038,.231,.047)
     f.rod(root,bend,.124,"291c39")
     f.rod(bend,claw,.073,base)
     f.ring(claw,.087,.14,.107,.02,glow,5,Vector3(-flank*.093,0,.103))
 f.part(body,Vector3.ZERO,key)
 var cap=key+"face"
 if not f.meshes.has(cap):
  for side in [-1,1]:
   f.rod(Vector3(.018*side,.148,.192),Vector3(.124*side,.182,.151),.032,base)
   f.box(.072*side,.124,.179,.047,.021,.024,glow)
   if big or k==4:
    f.ring(Vector3(.119*side,.044,.14),.055,.155,.064,.04,"ffdead",5,Vector3(.03*side,0,.057))
  if k==5:f.box(0,.022,.191,.139,.126,.044,"341825")
  if k==7:f.ring(Vector3(0,.256,0),.411,.137,.412,.84,base)
  f.box(0,.154,.183,.224,.017,.023,base)
  if k>=10:crown(f,k,big)
  elif big:
   match k:
    0:
     for side in [-1,1]:
      f.rod(Vector3(side*.124,.165,0),Vector3(side*.335,.54,0),.073,base)
      f.rod(Vector3(side*.22,.34,0),Vector3(side*.12,.521,.02),.045,glow)
    1:
     f.ring(Vector3(0,.247,0),.59,.08,.573,.99,base)
     f.ring(Vector3(0,.35,0),.412,.183,.411,.76,"a87035")
     f.box(0,.308,.205,.198,.069,.05,glow)
    2:
     for h in 3:f.ring(Vector3(.0,.23+h*.086,0),.53-h*.081,.129,.49-h*.069,1.14,base if h==1 else glow,7)
    3:
     for j in range(-2,3):f.ring(Vector3(j*.084,.362,0),.142,.42-abs(j)*.091,.17,.07,glow,6,Vector3(j*.11,0,-.2))
    4:
     f.box(0,.206,0,.472,.26,.46,base)
     f.box(0,.142,.239,.378,.061,.04,glow)
     for j in range(-2,3):f.box(j*.072,.031,.227,.051,.129,.083,STEEL)
    5:
     f.ring(Vector3(0,.33,.0),.32,.387,.31,1.27,CHARCOAL)
     for j in 3:f.ring(Vector3(0,.283+j*.098,.0),.415,.046,.405,1,glow)
    6:
     for side in [-1,1]:f.ring(Vector3(side*.17,.32,0),.19,.403,.212,.08,"e7faff",5,Vector3(side*.15,0,-.154))
     f.box(0,.031,.203,.23,.137,.134,base)
    7:
     for j in range(-3,4):f.ring(Vector3(j*.069,.331,0),.133,.44-abs(j)*.06,.18,.06,"dffaff",5,Vector3(j*.048,0,-.066))
     f.ring(Vector3(0,.232,0),.51,.09,.44,1,BRASS)
    8:
     for side in [-1,1]:
      f.rod(Vector3(side*.11,.215,0),Vector3(side*.374,.341,0),.129,CHARCOAL)
      f.ring(Vector3(side*.374,.421,0),.128,.252,.13,.01,glow,6,Vector3(-side*.098,0,0))
    9:
     f.ring(Vector3(0,.172,.02),.492,.469,.484,.84,CHARCOAL,8)
     f.ring(Vector3(0,.171,.216),.255,.26,.211,.77,glow,7)
     f.box(0,.182,.32,.065,.16,.061,DARK)
     for j in 10:
      var v=Vector3(cos(j*TAU/10),sin(j*TAU/10),0)
      f.rod(Vector3(0,.175,-.192)+v*.263,Vector3(0,.175,-.192)+v*.417,.048,glow)
  elif k==1 or k==5:
   f.box(0,.175,.015,.36,.064,.35,glow)
  elif k==3 or k==8:
   for s in [-1,1]:f.ring(Vector3(s*.058,-.019,.185),.012,.12,.038,3.6,"e8dda9",4)
  elif k==6:f.box(0,.126,.18,.245,.052,.061,glow)
  if not big:
   # Facial signatures belong to the head mesh, never to the rigid torso.
   match k:
    0:
     f.rod(Vector3(-.135,.24,.08),Vector3(.052,.222,.158),.041,"695344")
     f.rod(Vector3(.052,.222,.158),Vector3(.144,.197,.089),.039,"998469")
    1,12:
     for side in [-1,1]:
      f.rod(Vector3(side*.136,.184,.077),Vector3(side*.222,.31,-.27),.059,base)
      f.rod(Vector3(side*.18,.261,-.112),Vector3(side*.222,.31,-.27),.061,glow)
    2,14:
     f.ring(Vector3(0,-.009,.073),.348,.115,.298,1.22,"43525a",6)
     for side in [-1,1]:f.box(side*.109,-.012,.217,.047,.058,.032,STEEL)
    3,5:
     f.barrel(Vector3(0,.028,.135),Vector3(0,.019,.237),.114,base,7)
     f.barrel(Vector3(0,.019,.237),Vector3(0,.019,.25),.093,"311728",7)
     for j in 5:
      var angle=TAU*j/5
      var cusp=Vector3(cos(angle),sin(angle),0)
      f.rod(Vector3(0,.019,.251)+cusp*.09,Vector3(0,.019,.27)+cusp*.058,.02,glow)
    4,8,11:
     for side in [-1,1]:
      var jaw=Vector3(side*.132,.053,.136)
      var fang=Vector3(side*.147,-.042,.221)
      f.rod(jaw,fang,.054,base)
      f.rod(fang,fang+Vector3(-side*.058,-.053,.019),.032,"f8e595")
    6,13:
     for j in 3:
      f.ring(Vector3(0,.299,-.088*j),.089,.139,.103,.02,glow,4,Vector3(.04,0,-.117))
    7,9:
     f.box(0,.128,.19,.328,.103,.059,CHARCOAL)
     f.box(0,.128,.222,.263,.038,.016,glow)
     f.rod(Vector3(-.138,.181,.197),Vector3(.135,.181,.197),.026,STEEL)
    10:
     f.box(0,.282,.212,.131,.038,.025,"e7faff")
     f.box(0,.282,.213,.038,.131,.026,"e7faff")
 f.part(head,Vector3.ZERO,cap)
func insignia(f,role):
 if role==0:
  f.ring(Vector3(0,.694,.004),.517,.143,.49,.95,"168983")
  for i in 4:f.box(-.177+i*.119,.292,.235,.077,.13,.069,"ce8334" if i%2 else "fbcb59")
  f.rod(Vector3(-.187,.551,.194),Vector3(.203,.18,.219),.059,"237a72")
  f.part(body)
  f.barrel(Vector3(0,.329,.153),Vector3(0,.329,.205),.045,BRASS)
  f.part(head)
 else:
  f.ring(Vector3(0,.053,.076),.372,.136,.334,.98,"9f2428")
  for s in [-1,1]:f.rod(Vector3(.054*s,.044,.252),Vector3(0,.008,.251),.019,"f9d199")
  f.part(head)
  for s in [-1,1]:
   f.ring(Vector3(.314*s,.58,0),.289,.198,.313,.93,CHARCOAL,7)
   for j in 2:f.ring(Vector3(.317*s,.715,-.078+.153*j),.096,.214,.112,.049,STEEL,5)
  f.part(body)
func arm(f,i):
 if i==held_id:return
 held_id=i
 if held_prop:held_prop.queue_free()
 if i<0:return
 var key="hand%d"%i
 if not f.meshes.has(key):
  if i>=10:
   f.polar_prop(i)
   held_prop=f.part(elbows[0],Vector3.ZERO,key)
   return
  var col=["ff9440","a1cbaf","55e7f9","b391ff","ffcc57","dc9942","e56845","a2dcfd","5fd3f6","b884ff"][i]
  if i<4:
   for j in 3:f.box(0,-.315,.277+j*.072,.093,.109,.026,col if j==1 else BRASS)
   f.box(0,-.315,-.121,.111,.117,.057,CHARCOAL)
   f.box(0,-.315,.26,.077,.081,.76,LEATHER)
   if i in [0,3]:
    f.box(0,-.315,.671,.255,.41,.202,CHARCOAL)
    f.box(0,-.315,.682,.265,.085,.217,col)
   else:
    f.ring(Vector3(0,-.072,.57),.094,.576,.139,.043,col,5)
  else:
   var n=.37+(i%4)*.107
   f.box(0,-.4,.09,.141,.186,n,CHARCOAL)
   f.box(0,-.479,.099,.151,.067,n*.81,col)
   f.box(0,-.405,n*.5+.104,.117,.107,.062,STEEL)
   for side in [-1,1]:
    f.box(.073*side,-.381,.092,.024,.116,n*.67,col)
    for j in i%3+2:f.box(.087*side,-.39,.105-.042*j,.019,.088,.021,CHARCOAL)
    f.box(.094*side,-.386,.159,.014,.051,.047,"59edff")
   f.box(0,-.292,.072,.078,.036,n*.48,STEEL)
 held_prop=f.part(elbows[0],Vector3.ZERO,key)
var held_id=-1
var held_prop
