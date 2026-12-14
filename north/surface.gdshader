shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Linear data. All channels are seamless and share the two texture fetches.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D detail : repeat_enable, filter_linear_mipmap;
uniform int material_level = 1;
varying vec3 local_pos;
varying vec3 plane;
void vertex(){
 local_pos=VERTEX;
 plane=abs(NORMAL);
 if(COLOR.a<0.06){
  vec3 wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
  float sway=clamp(VERTEX.y*2.7,0.,1.);
  float wave=TIME*1.58+wp.z*1.71+wp.x;
  VERTEX.xz+=vec2(sin(wave),cos(wave*.61))*vec2(.037,.018)*sway;
 }
}
void fragment(){
 vec3 c=COLOR.rgb;
 float kind=COLOR.a;
 float glass=step(.92,kind);
 float steel=step(.7,kind);
 float glow=1.-step(.05,abs(kind-.5));
 float wet=1.-step(.03,abs(kind-.10));
 float timber=1.-step(.026,abs(kind-.30));
 float ground=1.-step(.03,abs(kind-.65));
 float fur=1.-step(.024,abs(kind-.40));
 float fabric=1.-step(.024,abs(kind-.57));
 float asphalt=1.-step(.024,abs(kind-.17));
 vec2 uv=plane.y>.69?local_pos.xz:(plane.x>plane.z?local_pos.zy:local_pos.xy);
 vec2 coarse=uv*(.53-.29*ground+.39*timber);
 // Drift the water highlights, keeping the banks and the rest of the world still.
 coarse+=wet*vec2(.041,.027)*mod(TIME,1000.);
 vec4 rock=texture(grain,coarse)-.5;
 vec2 detail_uv=uv*(1.2-.78*ground+.22*fabric+.67*fur-.54*steel);
 vec4 micro=texture(detail,detail_uv+wet*vec2(-.069,.027)*mod(TIME,1000.))-.5;
 float broad=mix(mix(rock.r,rock.g,ground),rock.b,timber);
 float flecks=mix(mix(micro.r,micro.b,ground+timber+wet),micro.g,steel);
 flecks=mix(flecks,micro.a,fur);
 flecks=mix(flecks,micro.b,asphalt);
 float relief=clamp(1.+broad*(.46+.41*ground+.25*timber+.56*asphalt-.27*fabric)+flecks*(.64+.45*fur+.17*fabric),.49,1.51);
 // Screen-space height gradients need no tangent buffers or extra samplers.
 if(material_level>0){
  float height=(broad*.37+flecks*.66)*(1.-glow)*(1.-glass);
  vec2 slope=vec2(dFdx(height),-dFdy(height));
  float strength=material_level==2?.98:.62;
  vec3 grad=vec3(clamp(slope,vec2(-.31),vec2(.31)),0.);
  NORMAL=normalize(NORMAL-(grad-NORMAL*dot(NORMAL,grad))*strength);
 }

 float sky=clamp((INV_VIEW_MATRIX*vec4(NORMAL,0.)).y*.50+.50,0.,1.);
 vec3 tint=mix(vec3(.61,.71,.87),vec3(1.10,1.06,.99),sky);
 tint+=ground*rock.r*vec3(.29,.055,-.21);
 float patina=smoothstep(.056,.37,rock.a+.14*micro.b);
 tint+=patina*(ground*vec3(.16,.065,-.15)+timber*vec3(-.13,-.082,-.04));
 tint+=fur*rock.b*vec3(.2,.09,-.04);
 tint+=asphalt*vec3(-.07,-.01,.025);

 float scuff=smoothstep(.19,.37,flecks+.21*broad)*steel;
 float edge=1.-clamp(dot(NORMAL,VIEW),0.,1.);
 edge=edge*edge*edge;
 vec3 body=mix(c,c*vec3(1.15,.79,.56),patina*steel*.65);
 ALBEDO=mix(body,vec3(.54,.59,.62),.37*scuff)*relief*tint;
 ROUGHNESS=clamp(.9-.54*steel-.68*wet+flecks*.23+.18*scuff,.12,1.);
 ROUGHNESS=clamp(ROUGHNESS+.15*patina*steel-.15*asphalt,.1,1.);
 METALLIC=.42*steel;
 SPECULAR=.27+.22*steel+.25*wet;
 ROUGHNESS=mix(ROUGHNESS,.14,glass);
 METALLIC*=1.-glass;
 ALBEDO=mix(ALBEDO,c*.68,glass);
 EMISSION=glass*(c*.44+vec3(.23,.48,.56)*edge)+glow*c*1.12+fur*edge*(c+.045)*.54+edge*(c+.052)*(.17+steel*.22)
  +vec3(.53,.84,1.)*(.022*steel*sky+wet*(.17*edge+.12*smoothstep(.21,.36,broad)));
}
