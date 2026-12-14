shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Linear data. All channels are seamless and share the two texture fetches.
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D detail : repeat_enable, filter_linear_mipmap;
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
 vec2 uv=plane.y>.69?local_pos.xz:(plane.x>plane.z?local_pos.zy:local_pos.xy);
 vec2 coarse=uv*(.53-.29*ground+.39*timber);
 // Drift the water highlights, keeping the banks and the rest of the world still.
 coarse+=wet*vec2(.041,.027)*mod(TIME,1000.);
 vec3 rock=texture(grain,coarse).rgb-.5;
 vec3 micro=texture(detail,uv*(1.52-.99*ground)).rgb-.5;
 float broad=mix(mix(rock.r,rock.g,ground),rock.b,timber);
 float flecks=mix(mix(micro.r,micro.b,ground+timber+wet),micro.g,steel);
 float relief=clamp(1.+broad*(.41+.4*ground+.34*timber)+flecks*.61,.54,1.45);
 float sky=clamp((INV_VIEW_MATRIX*vec4(NORMAL,0.)).y*.50+.50,0.,1.);
 vec3 tint=mix(vec3(.61,.71,.87),vec3(1.10,1.06,.99),sky);
 tint+=ground*rock.r*vec3(.29,.055,-.21);
 float scuff=smoothstep(.19,.37,flecks+.21*broad)*steel;
 float edge=1.-clamp(dot(NORMAL,VIEW),0.,1.);
 edge=edge*edge*edge;
 ALBEDO=mix(c,vec3(.54,.59,.62),.32*scuff)*relief*tint;
 ROUGHNESS=clamp(.9-.54*steel-.68*wet+flecks*.23+.18*scuff,.12,1.);
 METALLIC=.36*steel;
 SPECULAR=.27+.22*steel+.25*wet;
 ROUGHNESS=mix(ROUGHNESS,.14,glass);
 METALLIC*=1.-glass;
 ALBEDO=mix(ALBEDO,c*.68,glass);
 EMISSION=glass*(c*.44+vec3(.23,.48,.56)*edge)+glow*c*1.12+edge*(c+.052)*(.17+steel*.22)
  +vec3(.53,.84,1.)*(.022*steel*sky+wet*(.17*edge+.12*smoothstep(.21,.36,broad)));
}
