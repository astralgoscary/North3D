shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec3 center;
uniform vec3 velocity;
uniform float elapsed;
uniform vec4 tint : source_color;
uniform float radius;
varying float opacity;
void vertex(){
 vec3 seed=MODEL_MATRIX[3].xyz;
 float t=elapsed*(.62+fract(seed.x)*.62);
 vec3 p=seed+velocity*t;
 p.xz+=vec2(sin(t*1.22+seed.z),cos(t*.76+seed.y))*.33;
 p.y+=.14*sin(seed.x*11.+t*1.51);
 vec3 cell=vec3(18.,6.,18.);
 p=mod(p-vec3(center.x,0.,center.z)+vec3(9.,0.,9.),cell)-vec3(9.,0.,9.)+vec3(center.x,0.,center.z);
 float d=length(p-CAMERA_POSITION_WORLD);
 opacity=smoothstep(.5,2.1,d)*(1.-smoothstep(6.8,9.,length(p.xz-center.xz)))*smoothstep(.05,.5,p.y)*(1.-smoothstep(5.4,6.,p.y));
 opacity*=.78+.22*sin(seed.z*13.+t*3.);
 vec4 v=VIEW_MATRIX*vec4(p,1.);
 // Streak the fast ash and spindrift along their projected travel.
 vec2 flow=(VIEW_MATRIX*vec4(velocity,0.)).xy;
 vec2 offset=VERTEX.xy+flow*dot(flow,VERTEX.xy)*.32;
 v.xy+=offset*radius*(.54+fract(seed.z));
 POSITION=PROJECTION_MATRIX*v;
}
void fragment(){
 vec2 p=UV*2.-1.;
 float r=dot(p,p);
 ALBEDO=tint.rgb*(1.35+1.17*(1.-smoothstep(.0,.19,r)));
 ALPHA=tint.a*opacity*(1.-smoothstep(.0,.74,r));
}
