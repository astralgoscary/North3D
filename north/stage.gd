extends Node3D
const Figure=preload("res://figure.gd")
const Land=preload("res://land.gd")
var f=preload("res://forge.gd").new()
var home
var title_pet=-1
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var env=Environment.new()
var sky=ProceduralSkyMaterial.new()
var g
var field
var land
var hero
var pet
var pet_id=-1
var stage
var front
var companion
var fire
var sparks=[]
var light
var lamp
var heading=0.0
var tilt=.45
var range_cam=6.25
var tactical=false
var aim=Vector2(0,-1)
var focus
var time=0.0
var marker
var models=[]
var bolts=[]
var drops=[]
var fx=[]
var kick=0.0
func point(v,y=0.0):return Vector3(v.x/32,y,v.y/32)
func init(world):
 g=world
 world.add_child(self)
 add_child(cam)
 cam.current=true
 cam.near=.068
 cam.far=130
 cam.environment=env
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 env.sky.sky_material=sky
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("c7d9fb")
 env.ambient_light_energy=.77
 env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 env.fog_enabled=true
 env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure=1.32
 env.tonemap_white=3.5
 env.adjustment_enabled=true
 env.adjustment_contrast=1.06
 env.adjustment_saturation=1.12
 env.fog_density=.013
 env.fog_sky_affect=.18
 env.fog_light_color=Color("f5ba81")
 sky.sky_curve=.26
 sky.sun_angle_max=9
 sky.sun_curve=.12
 add_child(sun)
 sun.shadow_enabled=true
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 sun.directional_shadow_max_distance=34
 sun.light_color=Color("ffdfa8")
 sun.light_energy=1.68
 lamp=OmniLight3D.new()
 add_child(lamp)
 lamp.light_color=Color("ffc88b")
 lamp.omni_range=7
 quality()
 build_drift()
 title_scene()
 exhibition()
func quality():
 var q=clampi(int(g.extra.get("quality",1)),0,2)
 g.extra.quality=q
 f.mat.set_shader_parameter("material_level",q)
 var viewport=get_viewport()
 viewport.msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][q]
 viewport.scaling_3d_scale=[.70,.9,1.0][q] if OS.has_feature("android") else 1.0
 if land:
  for obj in land.pickup_nodes.values():
   if obj.visibility_range_end>0:obj.visibility_range_end=[23.,32.,51.][q]
 sun.shadow_enabled=q>0
 sun.directional_shadow_max_distance=38 if q==2 else 24
 sun.shadow_bias=.047
 sun.shadow_normal_bias=.79
 sun.shadow_blur=1.2
func title_scene():
 stage=f.node(self)
 var aurora=MeshInstance3D.new()
 aurora.mesh=QuadMesh.new()
 aurora.mesh.size=Vector2(100,36)
 aurora.position=Vector3(0,1,-42)
 var sky_mat=ShaderMaterial.new()
 sky_mat.shader=preload("res://polar.gdshader")
 aurora.material_override=sky_mat
 aurora.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 stage.add_child(aurora)
 front=Figure.new()
 companion=Figure.new()
 stage.add_child(front)
 stage.add_child(companion)
 front.human(f,-1,0,false,int(g.run.s.look),g.extra.lens,g.routes.paint())
 title_pet=g.pack.model()
 companion.dog(f,title_pet)
 front.position=Vector3(1.06,0,.12)
 front.rotation.y=-.62
 companion.position=Vector3(1.81,0,.34)
 companion.rotation.y=-.72
 var scene=Land.new()
 stage.add_child(scene)
 scene.f=f
 scene.zone=0
 scene.site=0
 scene.rng.seed=35
 f.box(0,-.16,0,85,.31,85,"515138")
 for i in 150:
  var a=Vector3(scene.rr(-6,6),0,scene.rr(-6,6))
  f.ring(a,scene.rr(.21,1.39),.013,scene.rr(.16,.92),1,"666037" if i%2 else "635438",6)
 f.part(scene)
 for j in 25:
  var h=scene.rr(3.5,8.4)
  f.ring(Vector3(scene.rr(-22,22),h*.5-2,-31),15,h,12,.018,"575775",7)
 f.part(scene)
 scene.rig(Vector3(6,0,-13))
 scene.pump.rotation.y=-.32
 scene.cabin(Vector3(-8,0,-9),0)
 for i in 35:
  var x=scene.rr(-16,16)
  var tree=scene.pickup(Vector3(x,0,scene.rr(-21,-11)),0)
  tree.scale*=scene.rr(.48,1.11)
 for i in 6:
  scene.pickup(Vector3(3.25+.96*i,0,-1.15*i),0)
 scene.pole(Vector3(-4,0,-5),2)
 scene.van(Vector3(-3.81,0,-5.8),0)
 # The portrait is set on a separate clearing without the perimeter rail.
 for item in scene.get_children():
  if item is MeshInstance3D and item.position==Vector3.ZERO and item.mesh.get_aabb().size.x<53 and item.mesh.get_aabb().size.y<1.6:item.hide()
 fire=f.node(stage,Vector3(.08,.02,.24))
 for i in 10:
  var a=i*TAU/10
  f.ring(Vector3(.277*cos(a),.033,.277*sin(a)),.16,.118,.157,.73,"514942",6)
  if i%2==0:f.rod(Vector3(.235*cos(a),.03,.235*sin(a)),Vector3(0,.14,0),.061,"4d2e20")
 f.part(fire)
 for i in 16:
  var c=Color("ffe271") if i%2 else Color("ff6a17")
  f.ring(Vector3.UP*.5,.12 if i<8 else .022,1,.12 if i<8 else .022,.05,c,5)
  var m=f.part(fire)
  var mat=StandardMaterial3D.new()
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.albedo_color=c
  m.material_override=mat
  sparks.append(m)
 light=OmniLight3D.new()
 fire.add_child(light)
 light.position=Vector3(0,.49,.27)
 light.light_color=Color("ff8933")
 light.omni_range=3
func set_land():
 if field:
  field.hide()
  field.queue_free()
 field=f.node(self)
 land=Land.new()
 land.install(field,f,g)
 hero=Figure.new()
 field.add_child(hero)
 hero.human(f,-1,0,false,int(g.run.s.look),g.extra.lens,g.routes.paint())
 hero.rotation.y=PI
 pet_id=-1
 tokens.clear()
 models.clear()
 bolts.clear()
 drops.clear()
 fx.clear()
 focus=point(g.hero)
 heading=0
 aim=Vector2.UP
 field.visible=g.page!="title"
func animal():
 if pet_id==g.pack.model():return
 if pet_id>=0:pet.queue_free()
 pet_id=g.pack.model()
 pet=Figure.new()
 field.add_child(pet)
 pet.dog(f,pet_id)
 pet.position=point(g.run.pet)
var drift=MultiMeshInstance3D.new()
var weather=ShaderMaterial.new()
var elapsed=0.0
var darkness=0.0
func build_drift():
 var quad=QuadMesh.new()
 quad.size=Vector2.ONE
 weather.shader=preload("res://drift.gdshader")
 quad.material=weather
 var batch=MultiMesh.new()
 batch.transform_format=MultiMesh.TRANSFORM_3D
 batch.mesh=quad
 batch.instance_count=680
 var random=RandomNumberGenerator.new()
 random.seed=4397
 for j in batch.instance_count:
  batch.set_instance_transform(j,Transform3D(Basis.IDENTITY,Vector3(random.randf()*18,random.randf()*6,random.randf()*18)))
 drift.multimesh=batch
 drift.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 drift.custom_aabb=AABB(Vector3(-14,-1,-14),Vector3(80,9,80))
 add_child(drift)
func climate(dt):
 drift.visible=g.page==""
 if not drift.visible:return
 elapsed+=dt
 var z=g.run.z()
 var dust=g.radio.kind()==5
 var factor=[.35,.72,1.][g.extra.quality]
 var density=330 if dust else [128,198,176,680,251][z]
 drift.multimesh.visible_instance_count=int(factor*density)
 var tint=Color("c7ed68ab") if dust else [Color("e8d0839d").lerp(Color("eaff7fea"),darkness),Color("95ffc6ba"),Color("efb076ab"),Color("deeffff0"),Color("ff6a32df")][z]
 var polar=g.place>=32 and not dust
 if polar:
  tint=Color("62ffdadb").lerp(Color("bd95ffde"),.5+.5*sin(elapsed*.47))
  drift.multimesh.visible_instance_count=int(factor*maxi(density,255))
 weather.set_shader_parameter("elapsed",elapsed)
 weather.set_shader_parameter("center",point(g.hero))
 weather.set_shader_parameter("velocity",Vector3(.54,.38,.29) if polar else Vector3(1.72,.16,.41) if dust else [Vector3(.26,.076,.07),Vector3(.11,.14,.09),Vector3(1.54,-.21,.39),Vector3(.67,-1.35,.31),Vector3(-.42,.68,.18)][z])
 weather.set_shader_parameter("tint",tint)
 weather.set_shader_parameter("radius",.083 if dust else [.049,.064,.053,.073,.055][z])
func day(portrait):
 var z=g.run.z() if g.page!="shelter" else 0
 var hour=fmod(g.run.s.time,g.cfg.day)/g.cfg.day
 var eclipse=g.radio.kind()==15 and g.page==""
 darkness=0. if portrait else (1. if eclipse else smoothstep(.602,.704,hour)*(1.-smoothstep(.932,1.,hour)))
 var sun_arc=clampf(sin(PI*hour/.65),0,1)
 var dusk=(1.-sun_arc)*(1.-darkness)
 var horizon=Color("ffac67").lerp(Color("fbe7c6"),sun_arc)
 sky.sky_top_color=Color("397ba4").lerp(Color("0a183c"),darkness)
 sky.sky_horizon_color=Color("ffbe73") if portrait else horizon.lerp(Color("3a456b"),darkness)
 var air_color=Color(["c7d2a0","7bb2a2","e7b48c","b9d9eb","bf7061"][z])
 env.fog_light_color=Color("738bb6") if portrait else air_color.lerp(Color("ed9263"),dusk*.51).lerp(Color("25315a"),darkness)
 env.fog_density=.012 if portrait else .005+darkness*.009+.004*dusk
 env.adjustment_saturation=1.04 if portrait else [1.02,.93,1.08,.91,.96][z]
 env.adjustment_contrast=1.09 if portrait else lerpf(1.12,1.03,darkness)
 env.ambient_light_color=Color("b1dafa") if portrait else Color(["cbdace","b0d8d1","ffd4bd","c7d9fb","e8c7ca"][z]).lerp(Color("7297e4"),darkness)
 env.ambient_light_energy=.87 if portrait else lerpf(.65,.38,darkness)
 sun.light_energy=1.86 if portrait else 1.65-.42*dusk-.99*darkness
 sun.light_color=Color("ffe2aa") if portrait else Color("ffae73").lerp(Color("fff3dc"),sun_arc).lerp(Color("84b5ff"),darkness)
 var yaw=-52.+minf(hour,.65)*150.-97.5*smoothstep(.66,.94,hour)
 sun.rotation_degrees=Vector3(-21,131,0) if portrait else Vector3(-29-30*sun_arc-14*darkness,yaw,0)
 if g.place>=32 and g.page=="":
  var polar_light=Color("2bceaf").lerp(Color("8373e2"),.5+.5*sin(time*.29))
  sky.sky_horizon_color=sky.sky_horizon_color.lerp(polar_light,.3+.43*darkness)
  env.fog_light_color=env.fog_light_color.lerp(polar_light,.18+.23*darkness)
  env.ambient_light_color=env.ambient_light_color.lerp(polar_light,.18)
 if g.radio.kind()==5 and g.page=="":
  env.fog_density=.051
  env.fog_light_color=Color("89b645")
 if eclipse:env.fog_light_color=Color("633359")
 lamp.visible=darkness>.002
 lamp.position=point(g.hero,2.21)+Vector3(sin(heading),0,cos(heading))*1.15
 lamp.light_energy=(4.25 if g.kit.equipped("Фонарь") else 2.25)*darkness
func update(dt):
 time+=dt
 var title=g.page in ["title","profile","book","pets","styles"]
 stage.visible=title
 booth.visible=g.page in ["book","pets"]
 field.visible=not title
 day(title)
 climate(dt)
 for ember in sparks:ember.visible=g.page!="book"
 if home:home.visible=g.page=="shelter"
 if title:
  cam.fov=35
  cam.position=Vector3(0. if g.extra.steady else sin(time*.27)*.09,1.16,4.23)
  cam.look_at(Vector3(0,1.012,0))
  if title_pet!=g.pack.model():
   title_pet=g.pack.model()
   var old_companion=companion
   companion=Figure.new()
   stage.add_child(companion)
   companion.dog(f,title_pet)
   companion.transform=Transform3D(old_companion.transform.basis.orthonormalized().scaled(companion.scale),old_companion.position)
   old_companion.queue_free()
  if g.page in ["book","pets"]:
   display_specimen()
   return
  if specimen:specimen.hide()
  front.show()
  front.rotation.y=-.62+spin
  light.position=Vector3(0,.49,.27)
  light.light_color=Color("ff8933")
  companion.show()
  front.equipment(f,g.kit.outfit())
  front.arm(f,g.kit.s.gun)
  front.pose(dt,Vector2.ZERO,false,time)
  companion.pose(dt,Vector2.ZERO,false,time)
  light.light_energy=3.4+.28*sin(time*13)
  for i in sparks.size():
   var a=i*2.4
   var t=fmod(time*1.43+i*.312,1.0)
   sparks[i].position=Vector3(cos(a)*.134,t*.78 if i>=8 else .057,sin(a)*.134)
   sparks[i].scale.y=.07+.36*(1-t) if i<8 else .045
  return
 if home:home.visible=g.page=="shelter"
 if g.page=="shelter":
  field.hide()
  lamp.visible=false
  home.walk(self,dt)
  return
 if g.page!="":dt=0
 animal()
 if g.page=="":g.pack.world(self,dt)
 var h=point(g.hero)
 hero.position=h
 if g.axis.length()>.01 and g.cooldown<.12:aim=g.axis.rotated(-heading)
 hero.equipment(f,g.kit.outfit())
 hero.arm(f,g.kit.s.gun)
 hero.rush=lerpf(hero.rush,1. if g.dash>0 else 0.,1.-exp(-dt*18.))
 hero.pose(dt,g.dash_dir if g.dash>0 else aim,g.axis.length()>.01 or g.dash>0,time)
 if g.invul>.65:hero.hit=.105
 var petdir=point(g.run.pet)-pet.position
 pet.position=point(g.run.pet)
 pet.pose(dt,Vector2(petdir.x,petdir.z),petdir.length()>.01,time)
 if g.run.pet_cd>.69:pet.swing=.29
 for e in g.mobs:
  if not e.has("model"):
   var m=Figure.new()
   field.add_child(m)
   m.human(f,e.kind,g.run.z(),e.boss>=0)
   e.model=m
   models.append(m)
   m.position=point(e.pos)
   m.rotation.y=PI
   m.phase=e.pos.x
  var m=e.model
  var d=point(e.pos)-m.position
  m.position=point(e.pos)
  var dir=e.facing
  if e.get("wind",0)>.12 and m.swing<=0:m.swing=.315
  m.pose(dt,dir,d.length()>.001,time)
 for m in models.duplicate():
  if not is_instance_valid(m):models.erase(m)
  elif m.fall>0:m.pose(dt,Vector2.ZERO,false,time)
 for fan in land.rotors:fan.rotation.z=time*.62+fan.get_parent().position.x
 land.beam.rotation.z=sin(time*1.7)*.21 if g.run.z() in g.run.s.pumps else -.12
 camera(dt,h)
 effects(dt)
 token("trail",g.trail.spot if g.trail.active() else Vector2.ZERO,"ffc950")
 token("story",g.story.spot if g.story.have_marker() else Vector2.ZERO,"49fbc8")
 token("stash",g.radio.cache_pos if g.radio.has_cache() else Vector2.ZERO,"e673ff")
 token("event",g.run.event_pos,"45ffff")
 var grave=g.run.s.grave
 token("loss",Vector2(grave.x,grave.y) if not grave.is_empty() and grave.place==g.place else Vector2.ZERO,"ffffff")
func camera(dt,h,expedition=true):
 range_cam=lerpf(range_cam,11.5 if tactical else 6.25,minf(1,dt*6))
 cam.fov=49
 var pitch=1.038 if tactical else tilt
 focus=focus.lerp(h,min(1,dt*12))
 if focus.distance_to(h)>2:focus=h
 var at=focus+Vector3.UP*.86
 var back=Vector3(sin(heading)*cos(pitch),sin(pitch),cos(heading)*cos(pitch))
 kick=max(0,kick-dt)
 cam.position=at+back*range_cam+Vector3.UP*sin(time*90)*kick*.4
 cam.look_at(at)
 if not expedition:return
 for o in land.blockers:
  var v=o.position-at
  var distance=v.dot(back)
  var bounds=o.mesh.get_aabb()
  var wide=clampf(maxf(bounds.size.x,bounds.size.z)*.49,.6,3.08) if bounds.size.z<8. else .72
  var horizontal=Vector2(back.x,back.z).normalized()
  var flat=Vector2(v.x,v.z)
  var t=flat.dot(horizontal)
  var height=bounds.end.y*o.scale.y
  o.visible=not (t>0 and t<range_cam*cos(pitch)+wide and abs(flat.cross(horizontal))<wide+.29 and .56+max(0,t-wide)*tan(pitch)<height)
func target(at):
 var p=cam.project_ray_origin(at)
 var v=cam.project_ray_normal(at)
 if v.y>=-.03:return Vector2(-200,-200)
 var hit=p+v*((.42-p.y)/v.y)
 return Vector2(hit.x,hit.z)*32
func strike(e,ranged):
 hero.swing=.315
 aim=e.pos-g.hero
 kick=0. if g.extra.steady else .065
 if ranged:
  var a=point(g.hero,1.27)
  var b=point(e.pos,.97)
  f.rod(a,b,.038,"75ffff")
  var bolt=f.part(field)
  var material=StandardMaterial3D.new()
  material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  material.albedo_color=Color("9bffff")
  bolt.material_override=material
  bolts.append([bolt,.11])
func impact(e,n):
 if e.has("model"):
  e.model.hit=.132
  if e.hp<=0:e.model.fall=.001
 if g.extra.numbers:drops.append([point(e.pos,1.94),.62,int(n)])
func effects(dt):
 for b in bolts.duplicate():
  b[1]-=dt
  if b[1]<=0:
   b[0].queue_free()
   bolts.erase(b)
 for d in drops.duplicate():
  d[1]-=dt
  d[0].y+=dt*1.2
  if d[1]<=0:drops.erase(d)
func bar(p,w,val):
 g.rect(p-Vector2(w*.5,0),Vector2(w,5),Color("2c1f1b"))
 g.rect(p-Vector2(w*.5,0),Vector2(w*val,4),Color("ff5f48"))
func hud():
 var center=g.screen*.5
 for e in g.mobs:
  var v=point(e.pos,(2.21*e.model.scale.y if e.has("model") else 2.25))
  if cam.is_position_behind(v):continue
  var p=cam.unproject_position(v)
  if e.get("wind",0)>0:
   g.draw_arc(p-Vector2(0,17),10,-PI/2,-PI/2+TAU*clampf(1-e.wind/.42,.01,1),30,Color("ff6644"),4,true)
  if e.mode=="listen":
   g.draw_circle(p-Vector2(0,10),12,Color("10212b"))
   g.ui.mark("question",p-Vector2(0,10),20,g.GOLD)
  if e.mode=="hunt":bar(p,67 if e.boss>=0 else 38,e.hp/e.max)

 if g.run.noise>0:
  var progress=clampf(1.-g.run.noise/g.run.senses.pulse,0.,1.)
  var wave=PackedVector2Array()
  for j in 33:
   var v=point(g.run.source+Vector2.RIGHT.rotated(TAU*j/32)*(20+progress*62),.12)
   if not cam.is_position_behind(v):wave.append(cam.unproject_position(v))
  if wave.size()==33:g.draw_polyline(wave,Color(1,.78,.38,.7*(1-progress)),2.,true)
 for o in g.run.zones:
  var poly=PackedVector2Array()
  for j in 32:
   var pos=point(o.p+Vector2.RIGHT.rotated(TAU*j/32)*o.r,.04)
   if not cam.is_position_behind(pos):poly.append(cam.unproject_position(pos))
  if poly.size()==32:
   var active=o.p.distance_squared_to(g.hero)<o.r*o.r
   g.draw_colored_polygon(poly,Color("ff342a69") if active else Color("ff342a36"))
   poly.append(poly[0])
   g.draw_polyline(poly,Color("ff775e"),2.5)
   if active:
    var k=clampi(ceili(32*o.t/maxf(.01,o.get("duration",o.t))),1,32)
    g.draw_polyline(poly.slice(0,k+1),Color("ffe69e"),3.2,true)
 var impact=g.run.danger_time()
 if impact<INF and g.extra.get("guard",0)<=0 and impact>g.invul:
  var pos=cam.unproject_position(point(g.hero,2.35))
  pos.x=clampf(pos.x,110,g.screen.x-110)
  pos.y=clampf(pos.y,119,g.screen.y-125)
  var can_dash=g.dash_cd<=0
  g.ui.tile(pos.x-78,pos.y-21,156,36,Color("36191df5"),g.ui.RED)
  g.ui.mark("dash" if can_dash else "vital",pos+Vector2(-57,-3),24,g.ui.RED)
  g.label(pos+Vector2(-43,3),("Рывок" if can_dash else "Беги")+"  %.1f с"%(ceilf(impact*10.)*.1),16,g.WHITE)
 for d in drops:
  if cam.is_position_behind(d[0]):continue
  var p=cam.unproject_position(d[0])
  var age=.62-d[1]
  if age<.22:
   for i in 6:
    var v=Vector2.RIGHT.rotated(i*TAU/6+age)
    var q=p+Vector2(0,27)+v*(8+age*123)
    g.draw_line(q,q+v*(8-age*32),Color(1,.75,.32,1-age/.22),2)
  g.text_b(p+Vector2(1,2),str(d[2]),20,g.INK)
  g.text_b(p,str(d[2]),20,g.GOLD)
 if g.trail.active():return
 if g.story.active() and not g.run.horde.active():return
 if g.locator.guide():return
 if not g.run.z() in g.run.s.pumps:g.run.arrow(g.run.rig,g.GOLD)
 if g.run.target()!=null:g.run.arrow(g.run.target(),Color("ff4d38"))
 if g.run.s.step>=7 and not g.radio.active():
  var id=g.run.z()*2
  var completed=id+1 in g.run.s.wins
  var goal="Качалка  •  %d м"%ceili(g.hero.distance_to(g.run.rig)/32)
  if g.run.z() in g.run.s.pumps:
   if completed:goal="Район зачищен"
   elif g.run.target()!=null:goal="Босс  •  %d м"%ceili(g.hero.distance_to(g.run.target())/32)
   else:goal="До босса  •  %d побед"%(g.cfg.goal[int(id in g.run.s.wins)]-g.run.s.count[g.run.z()])
  if completed and g.run.z() in g.run.s.pumps and not g.routes.done(g.place):
   goal=g.routes.objective(g.place)
   if g.routes.current()==2:g.run.arrow(g.radio.cache_pos,Color.VIOLET)
  var inline=g.ui.minimal() and g.life.s.rad<=0
  var x=114 if inline else 20
  var y=(110 if g.ui.detailed() else 80) if inline else 164
  g.ui.tile(x,y,204,46,g.ui.GLASS)
  g.ui.mark("marker",Vector2(x+21,y+23),19,g.GOLD)
  g.label(Vector2(x+37,y+29),goal,12 if goal.length()>20 else 14,g.WHITE)
  g.ui.hot(x,y,204,46,"styles")
 if g.run.event_pos!=Vector2.ZERO:g.run.arrow(g.run.event_pos,Color.CYAN)
 var grave=g.run.s.grave
 if not grave.is_empty() and grave.place==g.place:g.run.arrow(Vector2(grave.x,grave.y),Color.WHITE)

func visit():
 if home:
  home.hide()
  home.queue_free()
 home=preload("res://shelter.gd").new()
 home.build(self)
 focus=Vector3(0,0,9)
 heading=0

func change_outfit():
 for actor in [front,hero]:
  var model=Figure.new()
  actor.get_parent().add_child(model)
  model.human(f,-1,0,false,int(g.run.s.look),g.extra.lens,g.routes.paint())
  model.transform=actor.transform
  actor.queue_free()
  if actor==front:front=model
  else:hero=model
var tokens={}
func token(id,at,col):
 if at==Vector2.ZERO:
  if tokens.has(id):
   tokens[id].queue_free()
   tokens.erase(id)
  return
 if not tokens.has(id):
  f.box(0,.29,0,.81,.58,.68,"303642")
  f.box(0,.624,0,.86,.11,.72,col)
  f.box(0,.32,0,.127,.62,.711,col)
  for side in [-1,1]:
   f.box(.294*side,.334,0,.072,.677,.763,"64737a")
   for j in 3:f.box(.414*side,.157+j*.138,0,.038,.045,.473,col)
  f.box(0,.373,.371,.241,.192,.063,"192835")
  f.box(0,.369,.406,.133,.081,.028,"89fcfa")
  f.ring(Vector3.UP*1.32,.26,.38,.26,.05,col,5)
  if id=="trail":
   f.box(0,.96,0,.51,.67,.36,"298883")
   f.box(0,1.21,0,.57,.19,.411,"efab44")
   for side in [-1,1]:f.box(.18*side,.97,0,.056,.63,.423,"262e40")
   for side in [-1,1]:
    f.ring(Vector3(.26*side,.105,.9),.26,.09,.27,1,col,7)
    for j in 3:f.ring(Vector3(.26*side+(j-1)*.128,.104,.706+.037*abs(j-1)),.1,.09,.117,1,col,6)
   f.box(-.38,1.04,0,.036,1.74,.04,"98acaa")
   f.box(-.08,1.75,0,.6,.32,.047,"ffc950")
   f.box(-.08,1.75,0,.14,.34,.051,"213941")
  if id=="story":
   f.box(0,.86,0,.68,.41,.48,"b64f31")
   f.box(0,.889,.249,.51,.23,.028,"182638")
   for j in 5:f.box(-.18+j*.09,.88,.266,.045,.07+.101*absf(sin(j)),.021,"49fbc8")
   f.ring(Vector3(-.27,1.51,0),.048,1.08,.048,.6,"98acaa",6)
   f.ring(Vector3(-.27,2.05,0),.096,.119,.096,1,"ff8c21",6)
   f.ring(Vector3(0,1.58,0),.26,.23,.26,1,col,5)
  tokens[id]=f.part(field)
 tokens[id].position=point(at,.05+.041*sin(time*3))
var spin=0.0
var turned=false
var specimen
var booth=Node3D.new()
var backdrop=ShaderMaterial.new()
var rim=OmniLight3D.new()
func exhibition():
 stage.add_child(booth)
 booth.position=Vector3(110,0,0)
 var panel=MeshInstance3D.new()
 panel.mesh=QuadMesh.new()
 panel.mesh.size=Vector2(18,8)
 backdrop.shader=preload("res://exhibit.gdshader")
 panel.material_override=backdrop
 panel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 panel.position=Vector3(-1.8,.82,-1.72)
 booth.add_child(panel)
 f.ring(Vector3(0,.031,0),1.76,.118,1.76,1,"192835",36)
 f.ring(Vector3(0,.093,0),1.736,.017,1.736,1,"64737a",36)
 f.ring(Vector3(0,.118,0),1.674,.04,1.674,1,"263540",36)
 for i in 32:
  var a=TAU*i/32
  var b=Vector3(cos(a),0,sin(a))
  f.rod(b*(.713 if i%4==0 else .773)+Vector3.UP*.141,b*.815+Vector3.UP*.141,.012,"98acaa")
 f.part(booth,Vector3(-1.26,0,.05))
 booth.add_child(rim)
 rim.position=Vector3(-.59,1.65,-.79)
 rim.light_energy=4.7
 rim.omni_range=3.5
var specimen_key=-1
func display_specimen():
 front.hide()
 companion.hide()
 var is_dog=g.page=="pets"
 var j=g.pack.preview() if is_dog else g.ui.entry
 var z=g.ui.zone
 var code=100+j if is_dog else z*18+j
 if specimen_key!=code:
  if specimen:specimen.queue_free()
  specimen_key=code
  specimen=Figure.new()
  booth.add_child(specimen)
  var shade=Color(["cdf17a","55ffbf","ffa05f","96eeff","ff6551"][z])
  if is_dog:shade=Color("62d8bf")
  rim.light_color=shade
  backdrop.set_shader_parameter("glow",shade)
  if is_dog:specimen.dog(f,j)
  else:specimen.human(f,g.life.book_kind(z,j),z,g.life.is_boss(j))
  var norm=1.0/specimen.scale.y
  if not is_dog:specimen.scale*=norm*(.731 if g.life.is_boss(j) else .864)
 if is_dog:
  var child=g.pack.tab==0 and g.pack.parent() and not g.pack.adult(g.pack.parent())
  specimen.scale=specimen.scale/specimen.scale.y*(.83 if child else 1.46)
 specimen.show()
 specimen.position=Vector3(-1.26,.15,.05)
 specimen.rotation.y=.42+spin+(0. if turned or g.extra.steady else sin(time*.85)*.4)
 specimen.pose(.016,Vector2.ZERO,false,time)
 cam.position=booth.position+Vector3(0,1.27,4.44)
 cam.look_at(booth.position+Vector3(0,.96,0))
 light.position=booth.position+Vector3(-1.9,1.57,1.42)
 light.light_color=Color("c2ecff")
 light.light_energy=1.45
