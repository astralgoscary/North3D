extends RefCounted
# Flat-shaded indexed surfaces. One draw call for each independent moving part.
var pts=PackedVector3Array()
var normals=PackedVector3Array()
var colors=PackedColorArray()
var indices=PackedInt32Array()
var mat=ShaderMaterial.new()
var contact=ShaderMaterial.new()
var disc=PlaneMesh.new()
var wind=false
var polished=false
var furry=false
var timber={}
var finish=0.0
var lumens={}
var metals={}
var meshes={}
var transform=Transform3D.IDENTITY
func _init():
 mat.shader=preload("res://surface.gdshader")
 mat.set_shader_parameter("grain",preload("res://props.png"))
 mat.set_shader_parameter("detail",preload("res://units.png"))
 contact.shader=Shader.new()
 contact.shader.code="""shader_type spatial;
 render_mode unshaded, cull_disabled, depth_draw_never;
 void fragment(){
 float r=length(UV*2.-1.);
 ALBEDO=vec3(.009,.012,.019);
 ALPHA=(1.-smoothstep(.07,1.,r))*.57;
 }"""
 disc.material=contact
 disc.size=Vector2.ONE
 for col in ["4fc1cd","ffc950","53f1b0","ff4f7c","59edff","bffff4","89fcfa","ff3413","ff3a14","ff8229","ffbc38","ffc050","d1ff47","49fbc8","ff8c21","83e2ff","ff4836","c5e652","7cfeaa","ffaf43","9cf7ff","ff5827","f8e595"]:
  lumens[Color(col)]=true
 for col in ["926748","a77b53","72503b","594139","724632","ae7641","846a4b","9f6337","835332","925632","915032"]:
  timber[Color(col)]=true
 for col in ["98acaa","374b58","405666","364750","465564","53666a","5e7275","64737a","344654","f5b649","43525a","38515f","95b0ac","465668","394757","334755","365867","526880","273c48","213941","192835","313e49"]:
  metals[Color(col)]=true
func shade(parent,diameter,depth,y=.045):
 var n=MeshInstance3D.new()
 n.mesh=disc
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 n.position.y=y
 n.scale=Vector3(diameter,1,depth)
 return n
func pivot(at=Vector3.ZERO,yaw=0.0):
 transform=Transform3D(Basis(Vector3.UP,yaw),at)
func face(a,b,c,d,col):
 var i=pts.size()
 var n=transform.basis*((b-a).cross(c-a)).normalized()
 var raw=Color(col)
 var color=raw.srgb_to_linear()
 color.a=finish if finish>0.0 else (.5 if lumens.has(raw) else (.85 if metals.has(raw) else (.01 if wind else .24)))
 if finish==0. and color.a==.24:
  if furry:color.a=.40
  elif timber.has(raw):color.a=.30
  elif polished:color.a=.57
 var gradient=absf(a.y-b.y)>.024 and absf(n.y)<.95
 var lower=color.darkened(.23) if gradient else color
 for p in [a,b,c,d]:
  pts.append(transform*p)
  normals.append(n)
  colors.append(lower if p==a or p==d else color)
 indices.append_array(PackedInt32Array([i,i+2,i+1]))
 if a!=d:indices.append_array(PackedInt32Array([i,i+3,i+2]))
func ring(p,w,h,d,top,col,sides=8,shift=Vector3.ZERO,ang=0.0):
 var lo=p-Vector3.UP*h*.5
 var hi=lo+Vector3.UP*h+shift
 var a=Vector3.ZERO
 var b=Vector3.ZERO
 for i in sides+1:
  var t=(i+.5)*TAU/sides+ang
  var v=Vector3(cos(t)*w,0,sin(t)*d)*(.5/cos(PI/sides))
  if i:
   face(a,b,hi+v*top,lo+v,col)
   face(hi,hi+v*top,b,hi,col)
   if w>0:face(lo,a,lo+v,lo,col)
  a=lo+v
  b=hi+v*top
func box(x,y,z,w,h,d,col):
 if min(w,h,d)>.105 and (polished or min(w,h,d)>.41):
  var r=min(.065,min(w,d,h)*.14)
  var corners=[Vector3(w/2,0,d/2-r),Vector3(w/2-r,0,d/2),Vector3(-w/2+r,0,d/2),Vector3(-w/2,0,d/2-r),Vector3(-w/2,0,-d/2+r),Vector3(-w/2+r,0,-d/2),Vector3(w/2-r,0,-d/2),Vector3(w/2,0,-d/2+r)]
  var o=Vector3(x,y-h/2,z)
  var v=Vector3(0,h,0)
  var lip=minf(.027,r*.51) if polished or h>.58 else 0.0
  for j in 8:
   var a=o+corners[j-1]
   var b=o+corners[j]
   if lip>0:
    var edge_a=a+v-Vector3.UP*lip
    var edge_b=b+v-Vector3.UP*lip
    var top_a=a+v-(a-o).normalized()*lip
    var top_b=b+v-(b-o).normalized()*lip
    face(a,edge_a,edge_b,b,col)
    face(edge_a,top_a,top_b,edge_b,Color(col).lightened(.072) if not lumens.has(Color(col)) else col)
    face(o+v,top_b,top_a,o+v,col)
   else:
    face(a,a+v,b+v,b,col)
    face(o+v,b+v,a+v,o+v,col)
   face(o,a,b,o,col)
 else:ring(Vector3(x,y,z),w,h,d,1,col,4)
func barrel(a,b,r,col,sides=12):
 var up=(b-a).normalized()
 var side=up.cross(Vector3.FORWARD if abs(up.z)<.95 else Vector3.RIGHT).normalized()
 var old=transform
 transform=old*Transform3D(Basis(side,up,side.cross(up)),(a+b)*.5)
 ring(Vector3.ZERO,r*2,a.distance_to(b),r*2,1,col,sides)
 transform=old
func roundform(p,w,h,d,col,sides=8):
 # Continuous curved silhouette. Blend face and ellipsoid normals for stylized facets.
 var size=Vector3(w,h,d)*.5
 var bands=[Vector2(.001,-1),Vector2(.71,-.77),Vector2(1,-.27),Vector2(1,.27),Vector2(.71,.77),Vector2(.001,1)]
 var prev=Vector3.RIGHT
 for j in range(1,sides+1):
  var phase=TAU*j/sides
  var next=Vector3(cos(phase),0,sin(phase))
  var a=prev*bands[0].x+Vector3.UP*bands[0].y
  var b=next*bands[0].x+Vector3.UP*bands[0].y
  for i in range(1,bands.size()):
   var u=prev*bands[i].x+Vector3.UP*bands[i].y
   var v=next*bands[i].x+Vector3.UP*bands[i].y
   var start=pts.size()
   face(p+a*size,p+u*size,p+v*size,p+b*size,col)
   var vectors=[a,u,v,b]
   for t in 4:
    var normal=transform.basis*(vectors[t]/size).normalized()
    normals[start+t]=normals[start+t].lerp(normal,.67).normalized()
   a=u
   b=v
  prev=next
func rod(a,b,width,col,depth=-1.0):
 var up=(b-a).normalized()
 var side=up.cross(Vector3.FORWARD if abs(up.z)<.95 else Vector3.RIGHT).normalized()
 var old=transform
 transform=old*Transform3D(Basis(side,up,side.cross(up)),(a+b)*.5)
 box(0,0,0,width,a.distance_to(b),depth if depth>0 else width,col)
 transform=old
func bake(key=""):
 var data=[]
 data.resize(Mesh.ARRAY_MAX)
 data[Mesh.ARRAY_VERTEX]=pts
 data[Mesh.ARRAY_NORMAL]=normals
 data[Mesh.ARRAY_COLOR]=colors
 data[Mesh.ARRAY_INDEX]=indices
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
 mesh.surface_set_material(0,mat)
 if key!="":meshes[key]=mesh
 pts=PackedVector3Array()
 normals=PackedVector3Array()
 colors=PackedColorArray()
 indices=PackedInt32Array()
 finish=0.0
 pivot()
 return mesh
func node(parent,at=Vector3.ZERO):
 var n=Node3D.new()
 parent.add_child(n)
 n.position=at
 return n
func part(parent,at=Vector3.ZERO,key=""):
 var n=MeshInstance3D.new()
 n.mesh=meshes[key] if meshes.has(key) else bake(key)
 parent.add_child(n)
 n.position=at
 return n

# The polar relics share a palm socket and use one cached mesh per relic.
func polar_prop(i):
 var k=i-10
 var glow=["53f1b0","ff4f7c","83e2ff","ffc050","f8e595","ff8c21","59edff","d1ff47"][k]
 var hub=Vector3(0,-.33,.49 if k<4 else .36)
 var dark="273c48"
 var trim="95b0ac"
 barrel(Vector3(0,-.33,-.09),hub,.047,dark,7)
 for z in [.01,.18]:ring(Vector3(0,-.33,z),.123,.13,.06,1,glow,6)
 roundform(hub,.18,.18,.18,glow,6)
 match k:
  0,4:
   for j in range(1 if k==0 else 2):
    var r=.231 if k==0 else .136+.041*j
    var center=hub-Vector3.FORWARD*.123*j
    for n in 10:
     var a=Vector3.RIGHT.rotated(Vector3.UP if k==0 else Vector3.FORWARD,n*TAU/10)
     var b=Vector3.RIGHT.rotated(Vector3.UP if k==0 else Vector3.FORWARD,(n+1)*TAU/10)
     rod(center+a*r,center+b*r,.05,trim if n%2 else glow)
     if n%5==0:rod(hub,center+a*r,.028,dark)
  1:
   for side in [-1,1]:
    var top=hub+Vector3(0,.106,.126*side)
    barrel(top,hub+Vector3.DOWN*.16,.062,glow,6)
    roundform(top,.145,.15,.15,glow,6)
  2,7:
   for n in 6:
    var axis=Vector3.RIGHT.rotated(Vector3.UP if k==2 else Vector3.FORWARD,n*PI/3)
    var tip=hub+axis*(.24 if k==2 else .198)
    if k==2:tip+=Vector3.UP*.085
    rod(hub,tip,.05,dark)
    roundform(tip,.087,.155 if k==2 else .081,.097,glow,5)
  3:
   for side in [-1,1]:
    var a=hub+Vector3(0,.19*side,.076)
    var b=hub+Vector3(0,.11*side,.195)
    rod(hub,a,.09,trim)
    rod(a,b,.073,glow)
    rod(b,b+Vector3(0,.116*side,.116),.052,glow)
  5:
   for n in 5:
    var axis=Vector3.RIGHT.rotated(Vector3.FORWARD,n*TAU/5)
    rod(hub+axis*.109,hub+axis*.171+Vector3.FORWARD*.21,.055,glow if n%2 else trim)
   roundform(hub,.21,.21,.226,glow,7)
  6:
   for side in [-1,1]:
    var a=hub+Vector3(.113*side,0,-.188)
    var b=hub+Vector3(.071*side,0,.194)
    rod(a,b,.079,trim)
    rod(a+Vector3.UP*.055,b+Vector3.UP*.055,.034,glow)
