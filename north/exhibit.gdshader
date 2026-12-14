shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform vec3 glow : source_color;
void fragment(){
 vec2 p=(UV-vec2(.5))*vec2(18.,8.)-vec2(.54,0.);
 float r=length(p);
 vec2 grid=abs(fract(p*2.+.5)-.5);
 float lines=1.-smoothstep(.002,.008,min(grid.x,grid.y));
 float dots=1.-smoothstep(.012,.021,length(grid));
 float ring=1.-smoothstep(.003,.008,abs(r-1.35));
 float angle=atan(p.y,p.x);
 float ticks=step(.84,fract(angle*12.7324))*(1.-smoothstep(.018,.025,abs(r-1.40)));
 float sweep=smoothstep(.78,1.,cos(angle-TIME*.32));
 float arc=(1.-smoothstep(.006,.012,abs(r-1.32)))*sweep;
 ALBEDO=vec3(.004,.010,.018)+glow*(.013+exp(-r*r*.72)*.18+lines*.014+dots*.063+ring*.095+ticks*.108+arc*.28);
}
