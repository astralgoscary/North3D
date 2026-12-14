shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
void fragment(){
 vec2 p=UV;
 float t=TIME*.16;
 float glow=exp(-abs(p.y-.57)*8.);
 vec3 color=mix(vec3(.004,.013,.042),vec3(.044,.105,.182),smoothstep(.15,.48,p.y));
 color+=vec3(.77,.24,.085)*glow;
 float phase=24.*p.x+.52*sin(44.*p.x+t)+t;
 float y=.382+.038*sin(phase)+.017*cos(phase*2.7);
 float a=y-p.y;
 float curtain=smoothstep(-.009,.005,a)*exp(-abs(a)*18.);
 float thread=.63+.22*sin(p.x*611.+phase*7.)+.14*sin(p.x*344.-t);
 color+=curtain*thread*mix(vec3(.03,.50,.36),vec3(.17,.12,.44),smoothstep(.0,.094,a));
 vec2 q=p*vec2(340.,123.);
 float hash=fract(sin(dot(floor(q),vec2(12.9898,78.233)))*43758.545);
 float star=step(.934,hash)*(1.-smoothstep(.0,.105,length(fract(q)-vec2(.5))));
 color+=star*(.46+.18*sin(t*8.+hash*230.))*(1.-smoothstep(.34,.48,p.y));
 ALBEDO=color;
}
