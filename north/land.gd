extends Node3D
var f
var rng=RandomNumberGenerator.new()
var zone
var site
var obstacles=[]
var blockers=[]
var beam
var pump
var torch
var pickup_nodes={}
var palette
const RUST="b34929"
const IRON="344654"
const ASH="64737a"
const WOOD="74452e"
const CREAM="f4de9f"
const PAINT="ffb331"
const SOIL=["798044","3d6555","b8683c","c1d6e4","503642"]
# Values are encoded in the vertex alpha by Forge. No extra material passes.
const WATER=.10
const TIMBER=.30
const EARTH=.65
const LITTER=["c7933f","8caf52","e9a264","e5f9ff","ad563e"]
const PEBBLES=["756d59","547065","884333","618ea5","302735"]
const TURF=["b2b550","78a465","e89f4e","8db7c5","b04c38"]
func rr(a,b):return rng.randf_range(a,b)
func pt(x,y,z):return Vector3(x,y,z)
func install(parent,geo,g):
 f=geo
 zone=g.run.z()
 site=g.place
 rng.seed=688+site
 parent.add_child(self)
 terrain()
 for i in 4:
  var v=Vector3(7+16*(i%3),0,12 if i<3 else 38)
  if site<8:cabin(v,i)
  elif site<16:frontier(i)
  else:district(i)
 for i in 4:van(Vector3(29.5 if i%2==0 else 33.8,0,25.5 if i==2 else 7+11*i),i)
 for i in 7:pole(Vector3(34.3,0,3+8.8*i),i)
 outer_posts()
 for o in g.resources:
  var v=Vector3(o.pos.x/32,0,o.pos.y/32)
  if blocked(v,.48) or (o.id==0 and Vector2(v.x,v.z).distance_to(Vector2(32,32))<1.4):
   for j in 20:
    v=Vector3(rr(1,63),0,rr(1,63))
    if not blocked(v,.53) and Vector2(v.x,v.z).distance_to(Vector2(32,32))>1.4:break
   o.pos=Vector2(v.x,v.z)*32
  var model=pickup(v,o.id)
  if o.id!=0:model.visibility_range_end=[23.,32.,51.][int(g.extra.get("quality",1))]
  pickup_nodes[o.key]=model
  model.rotation.y=rr(0,TAU)
  if o.id==0:
   model.scale*=rr(.72,1.16)
   blockers.append(model)
   obstacles.append([Vector2(v.x,v.z),Vector2(.19,.19),model])
 rig(Vector3(g.run.rig.x/32,0,g.run.rig.y/32))
func blocked(p,margin):
 for o in obstacles:
  var a=(Vector2(p.x,p.z)-o[0]).abs()-o[1]
  if max(a.x,a.y)<margin:return true
 return false
func clear_view(a,b):
 # Separating axes of the obstacle and the view segment.
 var middle=(a+b)/64.
 var half=(b-a)/64.
 var normal=Vector2(-half.y,half.x)
 for o in obstacles:
  if o[1].x<.3:continue
  var offset=middle-o[0]
  var limit=half.abs()+o[1]
  if absf(offset.x)>limit.x or absf(offset.y)>limit.y:continue
  if absf(offset.dot(normal))<=o[1].dot(normal.abs()):return false
 return true
func collide(p,r=.32):
 var v=p/32.0
 for o in obstacles:
  if not is_instance_valid(o[2]):continue
  var diff=v-o[0]
  var a=diff.abs()-o[1]-Vector2.ONE*r
  if max(a.x,a.y)>=0:continue
  if a.x>a.y:v.x-=a.x*(1 if diff.x>=0 else -1)
  else:v.y-=a.y*(1 if diff.y>=0 else -1)
 return v*32
func remove(key):
 var n=pickup_nodes.get(key)
 if n:
  blockers.erase(n)
  obstacles=obstacles.filter(func(o):return o[2]!=n)
  n.queue_free()
  pickup_nodes.erase(key)
# Flat patches share the ground mesh. Skip the buried faces of a closed cylinder.
func patch(p,w,d,col,sides=7,phase=0.0):
 var last=p+Vector3(w*cos(phase),0,d*sin(phase))
 for j in range(1,sides+1):
  var a=phase+TAU*j/sides
  var radius=1.+.19*sin(j*3.7+p.x+p.z+phase) if j<sides else 1.
  var v=p+Vector3(w*cos(a),0,d*sin(a))*radius
  f.face(p,v,last,p,col)
  last=v

func undergrowth():
 # Independent seed keeps the pickup and obstacle layout stable across art changes.
 var art=RandomNumberGenerator.new()
 art.seed=67390+site
 for i in 121:
  var x=2.8+5.8*(i%11)+art.randf_range(-.9,.9)
  var z=2.8+5.8*floor(i/11.0)+art.randf_range(-.9,.9)
  if abs(x-31.3)<3.75:continue
  f.pivot(Vector3(x,0,z),art.randf_range(0,TAU))
  var scale_patch=art.randf_range(.63,1.18)
  # Litter trails away from a dense pocket. Raised folds catch the sun.
  for k in 11:
   var angle=art.randf_range(-2.4,2.4)
   var origin=Vector3(cos(angle)*1.24,.014,sin(angle)*.87)*scale_patch
   origin.x+=(k-5)*.094
   var stem=Vector3(.09*art.randf_range(.55,1.77),.017,.041*sin(k*3.6))
   var rib=stem.cross(Vector3.UP)*(.37 if zone<3 else .65)
   var mid=origin+stem+Vector3.UP*.027
   var end=origin+stem*2.
   var c=Color(LITTER[zone]).darkened(art.randf_range(.04,.33))
   f.face(origin,mid+rib,end,mid,c)
   f.face(origin,mid,end,mid-rib,c.darkened(.23))
  patch(Vector3.UP*.002,1.38*scale_patch,.83*scale_patch,["656634","384a38","935231","a2bdce","372c37"][zone],9)
  match zone:
   0:
    # Folded fern fronds and a pair of woolly milkcaps.
    for j in 9:
     var dir=Vector3(cos(2.4*j),0,sin(2.4*j))
     var edge=dir.cross(Vector3.UP)*.092
     var mid=(dir*.29+Vector3.UP*(.37+.1*sin(4*j)))*scale_patch
     var tip=(dir*(.66+.15*cos(7*j))+Vector3.UP*.19)*scale_patch
     var fold=mid+Vector3.UP*.057
     f.face(Vector3.ZERO,mid+edge,tip,fold,"96ac44")
     f.face(Vector3.ZERO,fold,tip,mid-edge,"567a38")
    for j in 2:
     var a=Vector3(.69+.21*j,0,.14*j)*scale_patch
     var h=.192-.073*j
     f.ring(a+Vector3.UP*h*.5,.065,h,.065,.71,"e8ce90",5)
     f.ring(a+Vector3.UP*h,.25-j*.08,.103,.25-j*.08,.39,"cb5b28",6)
   1:
    patch(Vector3.UP*.009,1.23*scale_patch,.69*scale_patch,"316864",9)
    f.finish=WATER
    patch(Vector3.UP*.015,1.1*scale_patch,.54*scale_patch,"185364",9)
    f.finish=0.
    # Broken reflections along the opposite bank.
    for k in 5:
     var bank=Vector3((-.62+.27*k)*scale_patch,.018,-.32*scale_patch)
     var reach=Vector3(.14+.06*sin(k*3.5),0,.051*cos(k*2.1))
     f.face(bank,bank+Vector3.BACK*.029,bank+reach,bank,"86cbbe")
    for j in 4:
     var a=Vector3(.36*cos(j*2.4),.023+j*.002,.32*sin(j*2.4))*scale_patch
     patch(a,.14,.119,"699445",7,j)
     var base=Vector3(-.76+.11*j,0,.42+.157*cos(4*j))*scale_patch
     var tip=base+Vector3(.1*sin(2*j),.48+.16*sin(5*j),0)
     f.rod(base,tip,.028,"a8a24c")
     f.ring(tip,.065,.17,.065,.89,"935738",5)
     f.face(base,base+Vector3(-.11,.21,.05),tip+Vector3(-.24,.05,0),base,"799344")
    f.ring(Vector3(.36*scale_patch,.066,0),.069,.091,.069,1.95,"e5c2fa",6)
   2:
    for j in 4:
     var a=Vector3(.63*cos(j*2.4),0,.46*sin(j*2.4))*scale_patch
     var w=.55-j*.079
     var h=.23+.099*cos(4*j)
     f.ring(a+Vector3.UP*h*.5,w,h,w*.84,.91,"6e4139",5)
     f.ring(a+Vector3.UP*(h+.023),w*.93,.05,w*.79,.86,"e29b59",5)
     f.ring(a+Vector3.UP*(h+.082),w*.79,.074,w*.67,.72,"b36236",5)
   3,4:
    # Frost veins and lava seams split in different directions at each outcrop.
    var ice=zone==3
    var last=Vector3(-1.19*scale_patch,.012,0)
    for j in 6:
     var end=Vector3((-.8+.39*j)*scale_patch,.012,art.randf_range(-.28,.28))
     var shift=Vector3.BACK*(.013+.043*sin((j+.5)*PI/6))
     f.face(last-shift,last+shift,end+shift,end-shift,"4e8699" if ice else "ff5827")
     last=end
    for j in 4:
     var h=.24+.14*sin(j*4+1)
     var a=Vector3(-.41+.21*j,h*.5,.39+.09*cos(j))*scale_patch
     var shift=Vector3((j-1.5)*.09,0,.037)
     f.ring(a,.19,h*scale_patch,.21,.34,"75cadd" if ice else "211e2a",5,shift)
     f.ring(a+Vector3.UP*(a.y+.044)+shift,.067,.089,.071,.045,"e0f8ff" if ice else "ff4836",5)
 f.pivot()

func skyline(v,w,h,d,shift,i):
 var cliff=Color(["455565","324f50","9c513a","6184a0","4c3343"][zone]).lightened(.047*(i%3))
 var rim=["90a4ab","617866","d08a52","d9f3fb","794144"][zone]
 var peak=v+Vector3.UP*(h*.5)+shift
 var foot=v-Vector3.UP*(h*.5)
 var shelf=[.69,.74,.65,.51,.81][zone]
 var width=[.045,.19,.58,.085,.027][zone]
 var prev=[]
 for j in 8:
  var angle=TAU*j/7
  var dir=Vector3(w*cos(angle),0,d*sin(angle))*.54
  var edge=foot+dir
  var tip=peak+dir*width
  var ledge=edge.lerp(tip,shelf+.17*sin(4*(j%7)+i))
  ledge+=dir*(.04+.09*cos(i+j%7*2.4))
  if j:
   # Split ridges give distant slopes different planes toward the sun.
   var spur=(prev[0]+edge+ledge+prev[1])*.25
   spur+=(spur-v)*Vector3(.19,0,.19)
   f.face(prev[0],prev[1],spur,prev[0],cliff)
   f.face(prev[1],ledge,spur,prev[1],cliff.lightened(.065))
   f.face(ledge,edge,spur,ledge,cliff)
   f.face(edge,prev[0],spur,edge,cliff.darkened(.13))
   f.face(prev[1],prev[2],tip,prev[1],rim)
   f.face(prev[1],tip,ledge,prev[1],Color(rim).darkened(.14))
   f.face(peak,tip,prev[2],peak,rim)
  prev=[edge,ledge,tip]

# Far silhouettes and small flower heads have no visible bottom or interior.
# One fan avoids the capped cylinders used for solid foreground props.
func fan(base,radius,tip,col,sides):
 var prev=base+Vector3.RIGHT*radius
 for i in range(1,sides+1):
  var angle=TAU*i/sides
  var edge=base+Vector3(cos(angle),0,sin(angle))*radius
  f.face(prev,tip,edge,prev,col)
  prev=edge

func terrain():
 var col=Color(SOIL[zone])
 f.finish=EARTH
 f.box(32,-.16,32,174,.27,174,col)
 for i in 1440:
  var v=Vector3(rr(-5,69),-.019+i*.00001,rr(-5,69))
  patch(v+Vector3.UP*.0045,rr(.45,3.4)*.58,rr(.42,2.0)*.58,col.lightened(rr(-.12,.078)),5,i*2.4)
 f.finish=0.
 undergrowth()
 f.finish=.17
 f.box(31.3,.002,25,4.4,.018,102,"6e6658")
 f.box(31.3,.015,25,3.57,.013,102,"50565a")
 f.finish=0.
 for i in 34:
  f.box(31.3,.033,i*2-1,.087,.012,1.1,"d6bc82")
 for i in 230:
  # Chipped asphalt and broken aggregate replace full buried boxes.
  var pos=Vector3(rr(29.55,33.04),.025+.00001*i,rr(0,64))
  var w=rr(.03,.25)
  var d=rr(.15,.77)
  patch(pos,w*.68,d*.58,"363e44" if i%3 else "67685f",5,i*.19)
  patch(pos+Vector3(w,.002,d*.19),.043,.062,"988e75",4,i)
 for side in [-1,1]:
  for i in 41:
   f.box(31.3+side*1.662,.033,-.4+1.62*i,.047,.014,1.49,"aaa897")
   if i%4==0:
    f.box(31.3+side*2.08,.32,i*1.62,.095,.68,.103,IRON)
    f.box(31.3+side*2.08,.59,i*1.62,.105,.086,.117,PAINT)
 var ground=f.part(self)
 ground.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 f.wind=true
 for i in 1700:
  var x=rr(-4,68)
  var z=rr(-4,68)
  if abs(x-31.3)<2:continue
  var c=Color(TURF[zone]).darkened(rr(0,.38))
  for j in 3:
   var a=Vector3(x+rr(-.17,.17),0,z+rr(-.12,.12))
   var b=a+Vector3(.085,0,.04)
   var tip=a+Vector3(rr(-.16,.16),rr(.08,.32),.045)
   f.face(a,tip,b,a,c)
  if i%9==0:
   f.wind=false
   f.ring(Vector3(x,.016,z),rr(.2,.43),rr(.11,.24),.29,.53,PEBBLES[zone],5)
   f.wind=true
 f.wind=false
 var grass=f.part(self)
 grass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for i in 64:
  var a=TAU*i/64
  var rad=rr(68,89)
  var v=Vector3(32+cos(a)*rad,-1,32+sin(a)*rad)
  var h=rr(8,26)
  skyline(v+Vector3.UP*(h*.5-1),rr(20,46),h,rr(20,42),Vector3(rr(-4,4),0,0),i)
 for i in 178:
  var v=Vector3(rr(-10,74),0,rr(-10,74))
  if min(v.x,v.z)>-1 and max(v.x,v.z)<65:continue
  var h=rr(4,11)
  if zone<2:
   fan(v+Vector3.UP*h*.04,h*.26,v+Vector3.UP*h*.72,"203e3d",6)
   fan(v+Vector3.UP*h*.32,h*.19,v+Vector3.UP*h,"305549" if zone==0 else "365e53",6)
  else:
   var cap=[0,0,.81,.32,.063][zone]
   f.ring(v+Vector3.UP*h*.5,h*.48,h,h*.48,cap,["","","97492e","8abdd2","312b39"][zone],6,Vector3(1.3*cos(i),0,0))
 var distant=f.part(self)
 distant.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var detail=RandomNumberGenerator.new()
 detail.seed=731+site
 f.wind=true
 for j in 390:
  var spot=Vector3(detail.randf_range(0,64),0,detail.randf_range(0,64))
  if abs(spot.x-31.3)<2.08:continue
  for b in 6:
   var at=spot+Vector3(detail.randf_range(-.31,.31),0,detail.randf_range(-.3,.3))
   var tip=at+Vector3(.124*cos(b*2.4),detail.randf_range(.12,.35),.123*sin(b*2.4))
   var side=Vector3(-.061*sin(b*2.4),0,.061*cos(b*2.4))
   var mid=at.lerp(tip,.34)
   f.face(at,mid+side,tip,mid-side,Color(TURF[zone]).darkened(.11+b*.065))
   if b<2 and j%3==0:
    var hue=["ffcd56","c69af0","ff7821","edfaff","ff4836"][zone]
    fan(tip,.057,tip+Vector3.UP*.048,hue,5)
    fan(tip,.057,tip-Vector3.UP*.038,hue,5)
 f.wind=false
 f.part(self).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for i in 4:
  f.pivot([Vector3.ZERO,Vector3(50,0,0),Vector3(50,0,50),Vector3(0,0,50)][i],-i*PI*.5)
  for j in 26:
   f.box(2*j,.58,0,.16,1.23,.16,WOOD)
   if j%4==0:f.box(j*2,1.18,0,.17,.19,.17,PAINT)
  for y in [.42,.93]:f.box(25,y,0,50,.083,.08,"8f7252")
 f.part(self)
func pine():
 var bark=["613e2d","453632","673821","373e49","332936"][zone]
 var c=Color(["145742","12615b","965326","19485a","602c3c"][zone])
 f.finish=TIMBER
 f.ring(Vector3.UP*1.77,.31,3.54,.31,.31,bark,9)
 for j in 5:
  var v=Vector3(cos(j*1.257),0,sin(j*1.257))
  var root_tip=v*(.48+.085*cos(j*3.4))
  f.rod(Vector3.UP*.33,root_tip,.095,bark)
  f.rod(root_tip,root_tip+v*.16+v.cross(Vector3.UP)*.12,.047,bark)
  f.rod(v*.142+Vector3.UP*.12,v*.129+Vector3.UP*(.83+.22*sin(j)),.036,Color(bark).lightened(.09))
 # Tapered trunk flare and broken lower boughs catch light at ground level.
 f.ring(Vector3.UP*.245,.49,.49,.45,.52,Color(bark).darkened(.16),7)
 for j in 3:
  var stem=Vector3(cos(j*2.4),0,sin(j*2.4))
  var end=stem*(.41+.06*j)+Vector3.UP*(.68+.14*j)
  f.rod(Vector3.UP*(.44+.13*j),end,.082,bark)
  f.rod(end,end+stem*.041+Vector3.UP*.022,.068,"c89764")
 f.finish=0.
 for i in 5:
  var y=1.16+.68*i
  var w=1.14-.167*i
  if zone==1:
   y=1.65+.44*i
   w=1.18-.05*i
  if zone==2:
   y=1.62+.5*i
   w=.92-.083*i
  if zone==4:w*=.75
  var count=9-i
  var pine_color=c.lerp(Color(["68a453","689a46","ea9331","9ecbdf","c74c34"][zone]),.104*i)
  f.ring(Vector3.UP*(y+.47),w*1.32,1.58,w*1.32,.035,pine_color,7)
  for j in count:
   var a=j*TAU/count+1.41*i
   var dir=Vector3(cos(a),0,sin(a))
   var side=Vector3(-dir.z,0,dir.x)
   var l=w*(1.02+.21*sin(3.7*j+4*i))
   # Keep the canopy asymmetrical at long range.
   l*=1.+.118*sin(2*a+.41*i+zone)
   var root=Vector3.UP*(y+.54)
   var tip=Vector3.UP*(y-.19+.11*sin(j*7.4))+dir*l
   if i==0:f.rod(root,tip-Vector3.UP*.015,.045,bark)
   var edge=tip.lerp(root,.31)
   var ridge=edge+Vector3.UP*.37
   var left=edge+side*w*.315
   var right=edge-side*w*.315
   var tone=pine_color.lightened(.047*sin(3.8*j+i))
   var cap="e3f4ff" if zone==3 else tone.lightened(.043)
   f.face(tip,ridge,left,tip,cap)
   f.face(right,ridge,tip,right,cap)
   f.face(left,ridge,root,left,tone)
   f.face(root,ridge,right,root,tone)
   f.face(root,right,tip,left,tone.darkened(.32))
   if j%2==0:
    # Split tips break the continuous pyramidal silhouette.
    for s in [-1,1]:
     var fork=tip+side*.164*s*w+dir*.087*w-Vector3.UP*.13
     f.face(edge+side*w*.186*s,ridge,fork,tip,Color(cap).darkened(.11))
   if i<3 and j%3==1:
    var bud=ridge.lerp(tip,.57)
    var d=bud+dir*.26*w+Vector3.UP*(.16+.035*i)
    var leaf=Color(["9cbb4a","89b746","ffc05d","e3f4ff","f77844"][zone])
    f.face(bud-side*.11,d,bud+Vector3.UP*.095,bud-side*.11,leaf)
    f.face(bud+Vector3.UP*.095,d,bud+side*.11,bud+Vector3.UP*.095,leaf.darkened(.17))
   if zone==1 and i<3:
    var hanging=tip-Vector3.UP*(.32+.49*abs(sin(i*2+j*3.71)))
    f.face(tip-side*.083,tip+side*.083,hanging,tip-side*.083,"4a7649")
    f.face(tip,tip+dir*.13,hanging,tip,"618854")
   if zone==3 and i<3 and j%3==0:
    f.ring(tip-Vector3.UP*.145,.016,.34,.016,5.6,"b9eafa",4)
   if zone==4 and j%3==0:f.ring(tip,.04,.144,.041,.57,"ff4836",4)
 if zone in [2,4]:
  for i in 5:
   var dir=Vector3(cos(i*2.4),0,sin(i*2.4))
   var p=Vector3.UP*(.44+.17*i)
   f.rod(p,p+dir*.56+Vector3.UP*.32,.093,bark)
   f.rod(p+dir*.53+Vector3.UP*.31,p+dir*.65+Vector3.UP*.67,.062,bark)
 if zone==3:f.ring(Vector3.UP*4.91,.36,.535,.36,.02,"d9ebf7",7)
func pickup(p,id):
 var key="loot%d_%d"%[zone,id]
 if not f.meshes.has(key):
  if id==0:
   pine()
  elif id==1:
   var rock=Color(["736f65","607471","885537","839eaf","605563"][zone])
   f.roundform(Vector3.UP*.195,.97,.781,.839,rock,7)
   for j in 4:
    f.ring(Vector3(.39*cos(j*1.61),.21,.39*sin(j*1.61)),.38,.441,.36,.57,rock.lightened(.05*j),5,Vector3(.06,.035,0))
    f.rod(Vector3(-.18,.463,-.11+j*.065),Vector3(.028,.59,.034+j*.044),.028,"c1bda9")
   f.ring(Vector3(.42,.128,.16),.45,.31,.51,.71,"9d9c8d",6)
   for j in 5:
    var a=j*TAU/5
    f.ring(Vector3(.533*cos(a),.08,.52*sin(a)),.179,.176,.14,.45,rock.darkened(.19),4)
   for j in 3:
    var crystal=Vector3(.29+.053*j,.392,.18-.09*j)
    f.ring(crystal,.114,.24+.073*j,.121,.74,"7b988f" if zone!=3 else "90d8ff",5,Vector3(.055,0,0))
    f.ring(crystal+Vector3(.055,.16+.0365*j,0),.084,.08,.088,.05,"bdd8cf",5)
  elif id==2:
   for i in 7:
    var x=cos(i*2.4)*.25
    var z=sin(i*2.4)*.25
    var p1=Vector3(x,.35+.07*sin(i*3.7),z)
    f.roundform(p1,.417,.5,.439,"456c32" if i%2 else "547934",6)
    var outer=Vector3(x,0,z)
    var wing=Vector3(-z,0,x)*.44
    var leaf=p1+outer*1.33+Vector3.UP*.137
    f.face(p1-wing,leaf,p1+Vector3.UP*.08,p1-wing,"83a633")
    f.face(p1+Vector3.UP*.08,leaf,p1+wing,p1+Vector3.UP*.08,"5f8d3d")
    for j in 3:
     var tip=p1+Vector3(.172*cos(j*2.1),.222,.179*sin(j*2.1))
     f.ring(tip,.132,.124,.182,.05,"83a633",5,Vector3(x*.26,.026,z*.26))
     f.ring(tip+Vector3(x*.28,.04,z*.28),.078,.085,.077,.76,"ed4127" if j%2 else "b91f35",6)
  elif id==3:
   # Water barrels with a raised lid and steel bands.
   f.ring(Vector3.UP*.36,.60,.715,.60,1,"227697",12)
   for y in [.056,.256,.53,.707]:
    f.ring(Vector3.UP*y,.641,.051,.641,1,IRON,12)
   f.ring(Vector3.UP*.741,.565,.031,.565,1,"4fa6c2",12)
   f.ring(Vector3(.14,.77,.086),.14,.067,.14,.93,CREAM)
   for x in [-.16,.16]:f.box(x,.808,-.104,.044,.121,.055,IRON)
   f.box(0,.873,-.104,.363,.048,.057,"98acaa")
   f.ring(Vector3(.14,.806,.086),.086,.019,.086,.92,"35515d",6)
   for side in [-1,1]:
    f.box(0,.39,.304*side,.239,.205,.024,"d4ebd8")
    f.ring(Vector3(0,.389,.327*side),.121,.145,.031,.12,"277197",6)
  elif id==4:
   # Folded canvas tied to a wooden pallet.
   for j in 4:f.box(0,.061,(j-1.5)*.156,.808,.116,.14,WOOD)
   for j in 3:
    f.box(0,.162+j*.102,0,.688-.02*j,.098,.52,["965338","d9ac70","597969"][j])
   for j in [-1,1]:
    f.barrel(Vector3(-.338,.536,j*.13),Vector3(.338,.536,j*.13),.121,"dbac74",9)
    f.barrel(Vector3(.338,.536,j*.13),Vector3(.349,.536,j*.13),.074,WOOD,8)
    f.box(j*.23,.36,0,.052,.612,.56,IRON)
    f.box(j*.23,.34,.292,.081,.082,.039,PAINT)
    f.barrel(Vector3(-.339,.536,j*.13),Vector3(-.352,.536,j*.13),.076,WOOD,7)
    f.box(j*.23,.656,0,.052,.033,.437,IRON)
  else:
   var c=["247fa1","bd6b35","536678"][id-3]
   f.box(0,.256,0,.76,.489,.58,c)
   f.box(0,.51,0,.807,.082,.618,Color(c).lightened(.14))
   for s in [-1,1]:
    f.box(s*.259,.28,0,.065,.57,.644,IRON)
    f.box(0,.341,s*.31,.111,.13,.039,PAINT)
   for side in [-1,1]:
    f.box(0,.115,side*.298,.752,.071,.029,IRON)
    f.box(side*.323,.501,0,.074,.128,.649,IRON)
    for j in 3:f.box(.379*side,.198+j*.077,0,.027,.03,.371,Color(c).darkened(.36))
   f.box(0,.589,0,.284,.066,.103,PAINT)
   for j in [-1,1]:f.box(j*.136,.58,0,.056,.102,.097,IRON)
   for j in 3:f.box((j-1)*.082,.222,.302,.04,.055,.021,PAINT)
   for side in [-1,1]:
    f.box(0,.494,.333*side,.162,.071,.021,"53f1b0")
    f.box(.348*side,.53,0,.085,.069,.535,PAINT)
 var mesh=f.part(self,p,key)
 if id>=3:f.shade(mesh,1.27,1.08)
 else:
  f.shade(mesh,2.72 if id==0 else 1.79,2.72 if id==0 else 1.41)
 return mesh
# Rooftop panels reuse a single surface and give structures a readable top view.
func solar(x,y,z):
 f.box(x,y,z,1.59,.092,1.05,"98acaa")
 for col in 3:
  for row in 2:
   f.box(x+(col-1)*.506,y+.052,z+(row-.5)*.484,.477,.035,.452,"305478" if row!=col else "42698c")
func cabin(p,index):
 var roof=[RUST,"5b7452","c37731","465265","e9e1bc","657357","474e58","874334"][site]
 var wall=["ba7040","696342","cdab77","897863","d5cdb4","666752","565a60","8e5d4b"][site]
 if site<4:f.finish=TIMBER
 f.box(0,1.25,0,5,2.5,3.7,wall)
 f.finish=0.
 f.box(0,.21,0,5.14,.42,3.82,ASH)
 f.box(0,2.42,0,5.32,.18,4.06,roof)
 if site<4:
  for i in range(-1,2,2):
   f.rod(Vector3(0,3.58,0),Vector3(i*2.75,2.4,0),.18,roof,4.26)
  f.ring(Vector3(0,3,0),5,1.18,3.75,.01,wall,4)
  for j in 16:f.box(-2.4+j*.32,1.32,1.89,.056,2.11,.06,WOOD)
 else:
  f.box(1.31,2.84,-.82,1.12,.76,1.05,ASH)
  for i in 4:f.box(1.31,2.65+i*.113,-.267,.86,.046,.04,IRON)
 for s in [-1,1]:
  f.box(0,1,s*1.943,1.16,2.0,.14,IRON)
  for x in [-1.56,1.56]:
   f.box(x,1.48,1.95*s,1.02,1,.14,CREAM)
   f.box(x,1.48,2.04*s,.86,.855,.05,"213941")
   f.rod(Vector3(x-.57,1.27,2.09*s),Vector3(x+.55,1.65,2.09*s),.135,WOOD)
  f.box(s*2.52,1.34,0,.062,.32,3.68,roof)
 if site==4:
  f.box(0,2.48,2.03,1.16,1.16,.12,CREAM)
  f.box(0,2.48,2.12,.26,.91,.09,RUST)
  f.box(0,2.48,2.12,.91,.26,.09,RUST)
 if site in [0,7]:
  f.ring(Vector3(-1.43,3,-1),1.16,6,1.16,.83,ASH,12)
  for j in 4:f.ring(Vector3(-1.43,4.04+j*.48,-1),1.073,.24,1.073,1,RUST,12)
 if site in [2,5,6]:
  for s in [-1,1]:
   f.box(s*2,2,2.0,.13,4,.13,IRON)
  f.box(0,4,1.12,6,.32,3.4,PAINT)
 for side in [-1,1]:
  f.box(.375,1.06,side*2.034,.128,.071,.054,PAINT)
  f.box(0,1.66,side*2.028,.7,.247,.04,"35515d")
  f.box(0,2.19,side*2.035,.42,.089,.11,"f8e595")
  f.box(side*2.48,1.37,1.87,.159,2.34,.151,IRON)
  for j in range(-3,4):f.box(side*2.54,1.49,j*.5,.065,1.81,.056,Color(wall).darkened(.21))
  for x in [-1.56,1.56]:
   f.box(x,1.01,side*2.06,1.19,.078,.206,WOOD)
   f.box(x,1.49,side*2.075,.051,.88,.038,ASH)
   f.rod(Vector3(x-.467,1.83,side*2.123),Vector3(x+.457,1.27,side*2.123),.084,"aa7951")
 if site<4:
  for j in range(-4,5):
   for side in [-1,1]:f.rod(Vector3(0,3.675,j*.51),Vector3(side*2.77,2.492,j*.51),.067,Color(roof).darkened(.23))
  f.box(0,3.67,0,.215,.13,4.39,IRON)
  # Triangular gables fill the open ends of the pitched roof.
  for s in [-1,1]:
   var a=Vector3(-2.5,2.44,s*1.88)
   var b=Vector3(2.5,2.44,s*1.88)
   var c=Vector3(0,3.56,s*1.88)
   f.face(a,c,b,a,wall)
   f.barrel(Vector3(0,2.95,1.88*s),Vector3(0,2.95,1.96*s),.251,IRON,10)
   for j in range(-1,2):f.box(0,2.95+j*.11,s*1.966,.37,.034,.027,ASH)
  if index%2==0:
   for side in [-1,1]:
    f.box(side*2.49,1.26,2.0,.102,2.52,.103,ASH)
    f.box(side*2.61,2.43,0,.158,.154,4.36,ASH)
 else:
  for s in [-1,1]:
   f.box(s*2.53,2.7,0,.13,.45,3.99,wall)
   f.box(0,2.7,s*1.91,5.07,.45,.12,wall)
   f.box(0,2.97,s*1.91,5.29,.105,.22,"e8f8ff" if zone==3 else IRON)
  f.box(-1.65,3.11,0,.09,1.72,.09,IRON)
  for j in 4:f.box(-1.65,3.43+j*.16,0,1.28-.22*j,.052,.056,ASH)
  f.box(-1.65,4,0,.113,.15,.116,"ff3a14")
 if zone==3:
  for j in 13:
   var h=.16+.33*abs(sin(j*3.82))
   f.ring(Vector3(-2.41+j*.4,2.95-h*.5,2.02),.018,h,.018,6.5,"c2e4f4",5)
 if zone==1:
  for j in 8:
   var x=1.1+.184*j
   var h=.23+.82*abs(sin(j*3.81))
   f.ring(Vector3(x,2.48-h*.5,2.086),.036,h,.045,6.2,"42663d",5)
 if zone==4:
  for j in 3:
   f.box(-1.94,1+j*.24,2.14,.861,.129,.096,IRON)
   f.box(-1.94,1+j*.24,2.2,.747,.042,.033,"ff5827")
 if site>=4:solar(-.44,2.58,.65)
 elif site!=2:
  f.box(1.35,3.23,-.95,.49,1.16,.59,Color(wall).darkened(.22))
  f.box(1.35,3.82,-.95,.68,.136,.747,ASH)
  f.box(1.35,3.903,-.95,.414,.043,.472,"192835")
 for s in [-1,1]:
  f.box(s*.69,1.14,2.006,.096,2.19,.112,WOOD)
  f.rod(Vector3(s*.69,1.79,2.),Vector3(s*.69,2.14,2.56),.092,WOOD)
 f.box(0,2.203,2.31,1.66,.109,.778,roof)
 f.box(0,2.19,2.704,1.715,.138,.055,"98acaa")
 f.box(0,.151,2.25,1.71,.297,.536,ASH)
 var n=f.part(self,p)
 blockers.append(n)
 obstacles.append([Vector2(p.x,p.z),Vector2(2.58,2.03),n])
func van(p,index):
 var key="van_"+str(index)
 if f.meshes.has(key):
  var cached=f.part(self,p,key)
  obstacles.append([Vector2(p.x,p.z),Vector2(.84,1.77),cached])
  return
 var paint=[RUST,"498084","dac485","ba8734"][index]
 f.box(0,.55,0,1.64,.67,3.48,paint)
 f.box(0,1.04,-.49,1.52,.72,2.27,"273c48")
 f.box(0,1.48,-.49,1.63,.14,2.36,paint)
 for s in [-1,1]:
  for z in [-1.47,-.46,.53]:f.box(.753*s,1.1,z,.09,.71,.113,paint)
  for z in [-1.12,1.1]:
   f.barrel(Vector3(.69*s,.363,z),Vector3(.946*s,.363,z),.357,"202329")
   f.barrel(Vector3(.945*s,.363,z),Vector3(.974*s,.363,z),.198,ASH)
   f.barrel(Vector3(.974*s,.363,z),Vector3(.992*s,.363,z),.098,IRON,8)
   for j in 6:
    f.box(.976*s,.363+.151*cos(j*PI/3),z+.151*sin(j*PI/3),.033,.042,.042,IRON)
  f.box(.803*s,1.147,.43,.292,.149,.138,IRON)
  f.box(.832*s,.805,-.289,.057,.041,.224,CREAM)
  f.box(.646*s,.642,-1.756,.227,.204,.087,"cd3325")
  f.box(.59*s,1.614,-.48,.057,.157,2.04,IRON)
  f.box(.596*s,.688,1.747,.314,.17,.089,CREAM)
  f.box(0,.365,1.75*s,1.75,.185,.132,IRON)
 for j in range(-2,3):f.box(0,1.674,-.49+j*.445,1.29,.065,.056,IRON)
 if index%2==0:
  # Canvas baggage lashed to the roof rack.
  f.roundform(Vector3(0,1.84,-.71),1.14,.34,1.11,"68704a",8)
  for side in [-1,1]:
   f.box(side*.31,1.854,-.71,.074,.359,1.16,"433a32")
 else:
  f.barrel(Vector3(.13,1.698,-.61),Vector3(.13,1.89,-.61),.418,"21262c")
  f.ring(Vector3(.13,1.897,-.61),.44,.047,.44,1,ASH)
  f.ring(Vector3(.13,1.924,-.61),.22,.039,.22,.74,IRON)
 for side in [-1,1]:
  f.box(.69*side,1.044,.672,.06,.693,.058,paint)
  f.rod(Vector3(.62*side,.903,.688),Vector3(.14*side,1.129,.688),.033,IRON)
  f.box(.327*side,1.121,-1.64,.561,.371,.054,"213941")
  f.box(.76*side,.589,.006,.131,.277,1.24,Color(paint).darkened(.14))
  for z in [-1.12,1.1]:
   f.box(.803*side,.731,z,.137,.084,.817,IRON)
 f.box(0,.363,1.826,.371,.134,.029,CREAM)
 f.box(0,.905,1.056,1.07,.082,.79,Color(paint).darkened(.19))
 for i in 4:f.box(0,.53+i*.076,1.76,.75,.046,.076,IRON)
 # Distinct convoy markings, bonnet vents and roof equipment.
 for side in [-1,1]:
  f.box(side*.648,.899,1.197,.086,.027,.92,CREAM)
  f.box(side*.838,.626,-.055,.051,.103,1.248,CREAM)
  f.box(side*.62,.49,1.76,.16,.069,.061,"ff8c21")
 for j in 3:f.box(0,.954,.89+j*.125,.595,.036,.056,IRON)
 f.box(0,1.727,.295,1.145,.124,.131,IRON)
 for j in 4:f.box((j-1.5)*.275,1.731,.364,.189,.079,.04,"f8e595" if index==2 else CREAM)
 var n=f.part(self,p,key)
 obstacles.append([Vector2(p.x,p.z),Vector2(.84,1.77),n])
func pole(p,i):
 var key="pole_line" if i<6 else "pole_end"
 if f.meshes.has(key):
  blockers.append(f.part(self,p,key))
  return
 f.box(0,.38,0,.31,.76,.31,ASH)
 f.box(0,.741,0,.332,.102,.332,PAINT)
 for side in [-1,1]:
  f.rod(Vector3(0,4.09,0),Vector3(side*.693,4.633,0),.055,IRON)
  f.box(.87*side,4.851,0,.213,.061,.21,"4fc1cd")
 f.finish=TIMBER
 f.box(0,2.5,0,.17,5,.17,WOOD)
 f.finish=0.
 f.box(0,4.66,0,2.1,.12,.14,IRON)
 for s in [-1,1]:
  f.box(.87*s,4.8,0,.12,.29,.12,CREAM)
  if i<6:
   for j in 5:
    f.rod(Vector3(s*.87,4.89-.48*sin(j*PI/5),j*1.76),Vector3(s*.87,4.89-.48*sin((j+1)*PI/5),(j+1)*1.76),.026,IRON)
 blockers.append(f.part(self,p,key))
func rig(p):
 if f.meshes.has("pump_base"):
  pump=f.part(self,p,"pump_base")
  blockers.append(pump)
  beam=f.part(pump,Vector3.UP*3.95,"pump_arm")
  return
 f.box(0,.18,0,5.23,.36,2.45,IRON)
 for s in [-1,1]:
  for j in [-1,1]:
   f.rod(Vector3(1.16*s,.31,.77*j),Vector3(.0,3.91,.37*j),.207,PAINT)
  f.box(0,1.1,s*.71,1.95,.126,.14,IRON)
 f.box(-1.76,.932,0,1.1,1.23,1.48,RUST)
 for j in 5:f.box(-1.76,.56+j*.187,.76,.89,.071,.06,IRON)
 for side in [-1,1]:
  f.box(0,.339,side*1.224,5.26,.114,.079,PAINT)
  for j in 8:
   f.rod(Vector3(-2.41+j*.624,.019,side*1.241),Vector3(-2.21+j*.624,.296,side*1.241),.11,PAINT)
  f.barrel(Vector3(-2.11,.745,side*.825),Vector3(.58,.745,side*.825),.091,ASH)
  f.barrel(Vector3(0,3.92,.344*side),Vector3(0,3.92,.743*side),.299,RUST)
 # Motor flywheels, maintenance rungs and safety hoops.
 for side in [-1,1]:
  f.barrel(Vector3(-1.68,.955,.76*side),Vector3(-1.68,.955,.867*side),.47,IRON,10)
  f.barrel(Vector3(-1.68,.955,.867*side),Vector3(-1.68,.955,.89*side),.33,PAINT,10)
  f.barrel(Vector3(-1.68,.955,.89*side),Vector3(-1.68,.955,.94*side),.136,ASH,8)
  for x in [-2.4,-.99]:f.box(x,.853,1.099*side,.07,1.06,.073,PAINT)
  f.box(-1.69,1.386,1.099*side,1.5,.078,.078,PAINT)
 for j in 6:
  var h=1.56+j*.329
  f.box(0,h,.808-.111*h,2.27-.56*h,.074,.074,IRON)
 f.ring(Vector3(-1.77,1.64,0),.312,.213,.312,1,IRON)
 f.ring(Vector3(-1.77,1.82,0),.224,.187,.224,.91,"ffbc38")
 pump=f.part(self,p,"pump_base")
 blockers.append(pump)
 f.box(0,0,0,5.33,.36,.806,IRON)
 f.box(2.59,-.24,0,.63,1.84,1.03,RUST)
 f.box(-2.4,0,0,.6,.55,1.11,PAINT)
 f.box(2.91,-1.87,0,.073,3.15,.08,IRON)
 for side in [-1,1]:
  f.box(0,.152,.41*side,4.9,.087,.072,PAINT)
  f.box(2.59,-.27,.519*side,.645,.314,.049,CREAM)
  f.rod(Vector3(2.84,.609,.45*side),Vector3(3.061,-.281,.45*side),.118,RUST)
 beam=f.part(pump,Vector3.UP*3.95,"pump_arm")
# A local detour around inflated footprints keeps groups moving past cabins and cars.
func chase(e,h,dt):
 var delta=h-e.pos
 var step=e.speed*dt
 var next=e.pos.move_toward(h,step)
 var resolved=collide(next,.25)
 if resolved.distance_squared_to(next)>.0001 and delta.length()>2:
  var direction=delta.normalized()
  var turn=Vector2(-direction.y,direction.x)*step
  var left=collide(next+turn,.25)
  var right=collide(next-turn,.25)
  if not e.has("side"):e.side=1 if left.distance_to(h)<right.distance_to(h) else -1
  resolved=left if e.side==1 else right
 else:e.erase("side")
 e.pos=resolved.clamp(Vector2.ONE*12,Vector2.ONE*2036)
var rotors=[]
func frontier(i):
 var v=Vector3(9+i%2*31,0,9+floor(i/2.0)*30)
 if i==0:v=Vector3(24,0,16)
 if i==1:v=Vector3(12,0,11)
 if i==2:v=Vector3(17,0,36)
 var size=Vector2(1.4,1.4)
 var k=site-8
 var rotor=false
 match k:
  0:
   f.ring(Vector3.UP*4.1,.84,8.2,.84,.49,CREAM,10)
   f.ring(Vector3.UP*.76,.895,1.5,.895,.89,RUST)
   f.box(0,8.1,-.22,1,.94,1.66,CREAM)
   for j in 3:f.box(0,.23+j*.47,.44,.21,.075,.07,IRON)
   rotor=true
   size=Vector2(.46,.46)
  1:
   size=Vector2(3,1.57)
   for x in [-2.84,2.84]:
    for z in [-1.44,1.44]:f.box(x,1.55,z,.22,3.1,.22,WOOD)
   f.box(0,3,0,6.25,.21,3.53,RUST)
   for side in [-1,1]:solar(1.57*side,3.15,.23)
   for j in 4:
    for l in 4-j:
     var a=Vector3(0,.346+j*.615,(l+j*.5)*.7-1.05)
     f.rod(a-Vector3.RIGHT*2.64,a+Vector3.RIGHT*2.64,.66,WOOD)
     for x in [-2.66,2.66]:f.box(x,a.y,a.z,.06,.52,.51,"d19a57")
  2:
   size=Vector2(2.22,1.22)
   f.box(0,.31,0,5.35,.18,3.35,"427485")
   for j in 12:f.box(-2+j*.365,.57,0,.34,.23,2.45,"916b45")
   for x in [-1.97,1.97]:
    for z in [-1.12,1.12]:
     f.box(x,.77,z,.19,1.52,.19,WOOD)
     f.box(x,1.46,z,.2,.22,.2,CREAM)
   f.box(0,1.22,0,2.4,1.16,1.33,"245875")
   f.box(0,2.05,0,1.71,.66,1,CREAM)
   f.box(0,2.01,.54,1.28,.36,.07,IRON)
   f.box(0,2.86,0,.084,1.19,.084,IRON)
   f.box(.35,3.27,0,.74,.41,.09,RUST)
  3:
   for x in [-1,1]:
    for z in [-1,1]:
     f.rod(Vector3(x,0,z),Vector3(x*.27,9,z*.27),.152,CREAM)
     for j in 4:
      var a=1-j*.16
      f.rod(Vector3(x*a,j*2,z*a),Vector3(-x*(a-.16),j*2+2,z*(a-.16)),.089,RUST)
   for j in 4:f.box(0,1+j*2.2,0,2.15-j*.31,.19,2.15-j*.31,IRON)
   f.box(0,9.22,0,.17,2.77,.17,IRON)
   f.box(0,10.6,0,.27,.43,.27,"ff3a14")
  4:
   size=Vector2(3.01,1.45)
   for j in 2:
    var y=j*2.18+1.1
    var col=[RUST,"307784",PAINT][(j+i)%3]
    f.box(0,y,0,6,2.12,2.75,col)
    for a in 17:f.box(-2.8+a*.35,y,0,.096,1.97,2.83,Color(col).darkened(.16))
    for x in [-2.99,2.99]:
     for z in [-.88,.88]:f.box(x,y,z,.142,2.12,.109,ASH)
  5:
   f.ring(Vector3.UP*1.7,2.18,3.4,2.18,.56,ASH)
   f.ring(Vector3.UP*3,1.79,.48,1.79,.97,PAINT)
   for j in 12:
    var a=Vector3(cos(TAU*j/12),sin(TAU*j/12),0)
    var b=Vector3(cos(TAU*(j+1)/12),sin(TAU*(j+1)/12),0)
    var p=Vector3(0,4.82,0)
    f.face(p,p+2.43*a+Vector3(0,0,1),p+2.43*b+Vector3(0,0,1),p,CREAM if j%2 else "a9becb")
   f.rod(Vector3(0,4.8,0),Vector3(0,4.8,1.9),.141,IRON)
   f.box(0,4.8,1.9,.38,.38,.38,RUST)
  6:
   size=Vector2(2.7,2.7)
   f.ring(Vector3.UP*1.4,5.3,2.8,5.3,1,"526880",16)
   f.ring(Vector3.UP*2.77,5.6,.34,5.6,1,PAINT,16)
   for j in 5:
    var width=5.42*cos(j*PI/10)
    var top=5.42*cos((j+1)*PI/10)
    f.ring(Vector3.UP*(3.19+j*.52),width,.52,width,top/width,CREAM,16)
   f.box(0,1.12,2.63,1.08,2.24,.22,IRON)
   f.rod(Vector3(0,4.11,0),Vector3(.2,5.59,3.38),.821,ASH)
  7:
   size=Vector2(2.14,2)
   f.ring(Vector3.UP*2.9,4.16,5.8,4.16,1,IRON,14)
   for j in 5:f.ring(Vector3.UP*(j*1.26+.58),4.27,.17,4.27,1,RUST,14)
   f.ring(Vector3.UP*6,4.13,.52,4.13,.52,ASH,14)
   for j in 14:f.box(0,.2+j*.395,2.19,.66,.082,.131,PAINT)
   for x in [-.35,.35]:f.box(x,2.91,2.19,.09,5.78,.1,PAINT)
 for side in [-1,1]:
  var x=side*(size.x+.12)
  f.box(x,.3,.013,.159,.6,.205,IRON)
  f.box(x,.59,.013,.171,.156,.226,PAINT)
  f.box(x,.691,.013,.158,.065,.185,"f8e595")
 var n=f.part(self,v)
 blockers.append(n)
 obstacles.append([Vector2(v.x,v.z),size,n])
 if rotor:
  for j in 3:
   var a=Vector3(cos(j*TAU/3),sin(j*TAU/3),0)
   f.rod(a*.13,a*3.3,.277,CREAM)
   f.rod(a*3.3,a*3.79,.278,RUST)
  f.box(0,0,0,.6,.6,.59,IRON)
  rotors.append(f.part(n,Vector3(0,8.1,.81)))
func district(i):
 var variant=site-16
 var turn=(variant*.47+i*TAU/5.)
 var dist=8.8+2.1*((variant+i)%4)
 var at=Vector3(25+dist*cos(turn),0,25+dist*sin(turn))
 if i==0:at=Vector3(24+2*sin(variant),0,17)
 if at.distance_to(Vector3(32,0,32))<5.5:at.x+=11
 if at.distance_to(Vector3(38.75,0,14.06))<4:at.x-=5
 var size=Vector2(1.6,1.6)
 var color=["cc6133","258780","c69246","496f95","a53349"][zone]
 var kind=variant if i<2 else (variant+i*3)%16
 match kind:
  16:
   # Observatory and tilted telescope
   f.ring(Vector3.UP*.87,3.3,1.74,3.3,.98,IRON,12)
   f.ring(Vector3.UP*1.72,3.55,.17,3.55,1.,CREAM,12)
   f.roundform(Vector3.UP*1.83,3.3,3.28,3.3,"60869c",12)
   f.barrel(Vector3(0,2.5,.7),Vector3(.6,3.64,2.17),.51,CREAM)
   f.barrel(Vector3(.6,3.64,2.17),Vector3(.62,3.68,2.22),.425,"192835")
   f.barrel(Vector3(.62,3.68,2.22),Vector3(.63,3.7,2.24),.32,"59edff")
   for j in range(-2,3):f.box(j*.48,1.1,1.63-abs(j)*.122,.32,.46,.21,"ffc050")
  17:
   f.ring(Vector3.UP*.45,3,.87,3,.74,RUST,12)
   for j in 6:
    var p=Vector3(cos(j*TAU/6),0,sin(j*TAU/6))
    f.rod(p*.92+Vector3.UP*.74,p*.37+Vector3.UP*3.5,.15,CREAM)
   for j in 4:f.ring(Vector3.UP*(.94+j*.75),2.25-j*.35,.16,2.25-j*.35,1,RUST)
   f.ring(Vector3.UP*3.93,.81,.85,.81,.85,"ffbc38")
   f.ring(Vector3.UP*4.4,1.14,.24,1.14,.2,IRON)
  18,21:
   for x in [-1,1]:
    for z in [-1,1]:
     f.rod(Vector3(1.42*x,0,1.2*z),Vector3(1.01*x,4.3,.57*z),.22,IRON)
    f.rod(Vector3(-1.28,1,x),Vector3(1.05,3.65,x*.73),.14,ASH)
    f.rod(Vector3(1.28,1,x),Vector3(-1.05,3.65,x*.73),.14,ASH)
   f.box(0,4.23,0,3.35,.38,1.87,"d99035")
   for x in [-1,1]:f.barrel(Vector3(x,4.59,-.43),Vector3(x,4.59,.43),.61,IRON)
   f.box(0,1.52,0,1.95,2.,1.74,RUST if kind==18 else "2897ac")
   f.box(0,1.89,0,2.01,.71,1.82,"203548")
   f.box(0,2.51,0,2.17,.17,1.96,CREAM)
   f.box(0,3.22,0,.23,1.42,.25,ASH)
   for x in [-1,1]:f.box(.51*x,1.89,.925,.85,.57,.075,"72c6ce")
  19:
   for side in [-1,1]:
    f.ring(Vector3(side*1.23,1.26,0),1.2,2.51,1.91,.73,"accade",6)
    f.rod(Vector3(side*1.23,2.35,0),Vector3(0,3.34,0),.75,"86bbc9",1.48)
    for j in 3:f.ring(Vector3(.32*j*side,2.69-j*.27,.59),.04,.65+.24*j,.05,6.,"9cf7ff",5)
   f.ring(Vector3.UP*.3,2.35,.62,2.35,.77,IRON)
  20:
   for x in [-1,1]:
    f.ring(Vector3(.8*x,1.5,0),1.7,3.,1.78,.65,ASH,10)
    for j in 4:f.ring(Vector3(.8*x,3.27+j*.56,0),1.04,.56,1.04,.99,RUST if j%2 else CREAM)
    f.ring(Vector3(.8*x,5.27,0),1.14,.15,1.14,1,"ff5827")
   f.box(0,.78,1.02,3.16,1.56,.92,IRON)
   for j in range(-3,4):f.box(.43*j,.88,1.51,.25,.6,.06,"ff8c21")
  22:
   f.box(0,.26,0,3.88,.52,3.32,WOOD)
   f.box(0,1.42,0,2.87,2.32,2.52,"336b79")
   f.box(0,2.6,0,3.23,.22,2.79,CREAM)
   for j in range(-2,3):f.box(j*.52,1.73,1.28,.42,1.,.08,"ffbc38")
   for side in [-1,1]:
    f.box(1.61*side,1.2,1.39,.24,2.4,.26,WOOD)
    f.barrel(Vector3(1.6*side,.93,1.5),Vector3(1.6*side,.93,1.77),.46,IRON)
  23:
   f.ring(Vector3.UP*.22,3.74,.44,3.74,.85,"312636")
   for j in 9:
    var axis=Vector3(cos(j*2.4),0,sin(j*2.4))
    var h=1.62+2.51*absf(sin(j*3.7))
    var origin=axis*.91
    f.ring(origin+Vector3.UP*h*.5,.76,h,.72,.75,"77386b" if j%2 else "4c4687",5,axis*.61)
    f.ring(origin+Vector3.UP*(h+.32)+axis*.61,.57,.64,.54,.02,"ff4f7c" if j%2 else "83e2ff",5,axis*.15)
  0,8:
   for side in [-1,1]:
    for z in [-1,1]:
     f.rod(Vector3(side*1.4,0,z*1.4),Vector3(side*.94,4.1,z*.94),.19,WOOD if kind==0 else ASH)
     f.rod(Vector3(side*1.34,.3,z*1.34),Vector3(-side*.9,3.86,z*.9),.12,IRON)
   f.box(0,4,0,3.4,.28,3.4,IRON)
   f.box(0,4.79,0,2.58,1.41,2.58,color)
   for j in 4:
    f.pivot(Vector3.ZERO,j*PI/2)
    f.box(0,5.07,1.301,2.36,.66,.12,"254353")
    for x in [-.8,0,.8]:f.box(x,5.07,1.37,.064,.68,.08,CREAM)
   f.pivot()
   if kind==0:f.ring(Vector3.UP*5.99,3.5,.99,3.5,.24,WOOD,4)
   else:
    f.box(0,5.6,0,3.1,.19,3.1,CREAM)
    solar(.0,5.74,.86)
    f.box(0,6.65,0,.092,2.2,.092,IRON)
    f.barrel(Vector3(0,7.55,0),Vector3(1.53,7.34,0),.21,RUST,8)
  1,12:
   f.ring(Vector3.UP*3,2.85,6,2.85,.55,CREAM if kind==1 else IRON,12)
   for j in 3:f.ring(Vector3.UP*(1+j*1.81),2.72-.38*j,.54,2.72-.38*j,.96,color,12)
   f.ring(Vector3.UP*6,2.4,.3,2.4,1,IRON,12)
   f.ring(Vector3.UP*6.72,1.45,1.13,1.45,1,"ffc050" if kind==1 else "ff3a14",10)
   f.ring(Vector3.UP*7.55,2.14,.62,2.14,.08,color,12)
   for j in 6:
    var a=j*TAU/6
    f.box(.767*cos(a),6.7,.767*sin(a),.083,1.16,.086,IRON)
   f.ring(Vector3.UP*7.24,1.87,.139,1.87,1,IRON,12)
  2,10:
   for j in 11:
    var a=j*2.4
    var h=1.3+2.8*absf(sin(j+variant))
    var p=Vector3(cos(a),h*.5,sin(a))*(j%3*.28+.68)
    var hue=["dce3d2","c1bda9","aea389"][j%3] if kind==2 else ["875a98","be85cc","49fbc8"][j%3]
    f.ring(p,.89,h,.87,.55,hue,6,Vector3(.34*cos(a),0,.36*sin(a)))
    f.ring(p+Vector3(.34*cos(a),h*.5+.22,.36*sin(a)),.49,.44,.48,.01,hue,6)
  3,14:
   f.box(0,1.1,0,3.35,2.2,2.97,WOOD)
   for j in 9:f.box(0,.188+j*.23,1.49,3.4,.185,.094,color)
   for side in [-1,1]:
    f.rod(Vector3(0,3.5,0),Vector3(1.95*side,2.08,0),.21,"e2f3ff" if kind==3 else "804828",3.7)
    f.box(1.01*side,1.15,1.57,.62,.83,.1,"ffc050")
   f.box(0,.87,1.6,.74,1.74,.1,IRON)
   for side in [-1,1]:
    f.box(1.01*side,1.15,1.642,.062,.851,.051,WOOD)
    f.box(1.01*side,1.15,1.642,.66,.062,.051,WOOD)
   f.box(0,3.54,0,.178,.176,3.82,IRON)
   f.box(1.,3.,-.94,.36,1.29,.416,ASH)
   f.box(1.,3.65,-.94,.488,.139,.542,IRON)
   if kind==14:
    for s in [-1,1]:
     for z in [-1,1]:f.box(s*1.26,-.5,z*1.24,.24,1.27,.24,WOOD)
  4,9:
   f.ring(Vector3.UP*1.04,3.5,2.1,3.5,.78,ASH,16)
   f.ring(Vector3.UP*2.28,2.74,.5,2.74,1.28,ASH,16)
   f.ring(Vector3.UP*2.55,3.6,.17,3.6,1,IRON,16)
   f.ring(Vector3.UP*2.61,3.32,.07,3.32,1,"62abbe" if kind==9 else "d1ff47",16)
   for j in 6:
    var a=j*PI/3
    f.box(1.67*cos(a),1.48,1.67*sin(a),.18,2.96,.18,color)
   if kind==4:
    for j in 3:f.ring(Vector3(-.75+j*.75,3.35,0),.41,1.92,.41,.75,"395333",9)
  5,13:
   f.box(0,.3,0,.58,1.22,.58,WOOD)
   f.rod(Vector3(0,.66,0),Vector3(.44,2.37,.13),.32,WOOD)
   for j in 6:
    var p=Vector3(.82*cos(j*2.4),2.14+.55*sin(j*3.5),.8*sin(j*2.4))
    f.roundform(p,2,1.97,1.93,"a5c6cd" if kind==13 else "508134",7)
    for k in 4:f.ring(p+Vector3(.84*cos(k*1.5),-.43,.84*sin(k*1.5)),.17,.22,.18,.9,"ffc050" if kind==13 else "ce3825",6)
  6:
   size=Vector2(1.13,2.46)
   f.ring(Vector3.UP*.72,1.76,.98,4.69,1.37,color,8)
   f.ring(Vector3.UP*1.24,2.51,.18,6.52,.98,CREAM,8)
   f.box(0,1.97,.38,1.58,1.39,1.93,WOOD)
   f.box(0,2.25,1.36,1.41,.54,.074,"64a7b4")
   f.box(0,2.74,.38,1.93,.19,2.24,CREAM)
   f.box(0,4.3,.38,1.33,.098,.107,IRON)
   f.box(0,4.764,.38,.157,.216,.155,"ff3a14")
   for side in [-1,1]:
    f.box(side*.346,2.25,1.409,.065,.574,.054,CREAM)
    f.box(side*.834,2.25,.38,.099,.562,1.498,"64a7b4")
   f.box(0,3.74,.38,.124,2,.124,IRON)
  7,15:
   for j in 6:
    var offset=Vector3(cos(j*2.4),0,sin(j*2.4))
    var h=1.82+2.4*absf(sin(j*3.71))
    f.ring(offset+Vector3.UP*h*.5,1.28,h,1.37,.74,"9e593b" if kind==7 else "393043",6)
    f.ring(offset+Vector3.UP*h,.96,.095,1.04,.94,"ff5827" if kind==15 else CREAM,6)
  11:
   for j in 6:
    var diameter=3.9*cos(j*PI/13)
    f.ring(Vector3.UP*(.2+j*.4),diameter,.4,diameter,cos((j+1)*PI/13)/cos(j*PI/13),"9fc9da" if j%2 else "e6e7d3",12)
   f.box(0,.71,1.93,1.25,1.44,1.18,IRON)
   f.box(0,.61,2.55,.93,1.22,.11,color)
 var node=f.part(self,at)
 if kind==14:node.position.y=1.
 obstacles.append([Vector2(at.x,at.z),size,node])
 blockers.append(node)

# Three outposts in the new eastern and southern districts.
var posts=[]
func outer_posts():
 var points=[Vector2(56,8+site*7%34),Vector2(8+site*11%32,56),Vector2(55+site%5,55+site*3%5)]
 var paint=["278781","678e4d","c16439","468cbe","9c3843"][zone]
 for i in 3:
  var p=points[i]
  if i==1 and absf(p.x-31.3)<4:p.x=24
  posts.append(p*32.)
  var key="outpost_%d_%d"%[zone,i]
  if not f.meshes.has(key):
   f.box(0,.13,0,3.44,.26,3.14,"465564")
   for s in [-1,1]:
    for t in [-1,1]:
     f.box(1.42*s,1.53,t*1.3,.18,3.06,.18,"594139")
     f.box(1.42*s,.66,t*1.3,.21,.21,.21,"ffbc38")
    f.box(1.42*s,1.28,0,.11,.14,2.6,"724632")
    f.box(1.42*s,2.53,0,.11,.14,2.6,IRON)
   f.box(0,2.95,0,3.85,.17,3.49,paint)
   f.box(0,3.07,0,3.95,.09,3.56,CREAM)
   match i:
    0:
     for s in [-1,1]:
      f.box(0,1.28,s*1.28,2.83,2.04,.13,paint)
      f.box(0,1.32,s*1.37,.27,1.21,.04,CREAM)
      f.box(0,1.32,s*1.37,1.21,.27,.04,CREAM)
     for j in 3:f.box(.23,.47+j*.46,-.05,1.61,.41,.8,"927053")
    1:
     for j in 3:
      f.ring(Vector3(j-1,.98,0),.91,1.57,.91,1,paint,10)
      for h in [.48,1.46]:f.ring(Vector3(j-1,h,0),.96,.1,.96,1,IRON,10)
     for s in [-1,1]:
      f.rod(Vector3(1.43*s,.42,-1.3),Vector3(1.43*s,2.56,1.3),.11,IRON)
    2:
     for j in 8:f.box(0,.38+j*.34,1.34,1.06,.075,.085,CREAM)
     for s in [-1,1]:
      f.box(.48*s,1.58,1.34,.11,3.12,.13,IRON)
      f.box(0,3.79,s*1.24,2.96,.15,.13,paint)
      f.rod(Vector3(s*1.42,3.11,1.24),Vector3(0,6.5,0),.115,IRON)
     f.box(0,4.86,0,.18,3.56,.18,IRON)
     f.box(.64,5.98,0,1.31,.68,.08,paint)
     f.ring(Vector3.UP*6.7,.35,.42,.35,.7,"ff5827",8)
   f.box(0,2.7,1.33,.72,.18,.17,"f8e595")
  var model=f.part(self,Vector3(p.x,0,p.y),key)
  blockers.append(model)
  obstacles.append([p,Vector2(1.72,1.57),model])
