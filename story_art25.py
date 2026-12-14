from pathlib import Path
import random,math
out=['<svg xmlns="http://www.w3.org/2000/svg" width="2400" height="420" viewBox="0 0 2000 350">']
for j,(top,sky,far,sun,low) in enumerate([('173457','f28d60','834c50','ffdb94','382f43'),('183551','56b5ae','336873','ffeabd','143750'),('202049','b87cab','583c75','ffc788','342445'),('0b193f','34b0bd','22517b','d3ffec','122e57'),('421f49','ff6c56','a33845','ffe279','492439')]):
 r=random.Random(54+j)
 out.append(f'<g transform="translate({400*j} 0)"><defs><linearGradient id="g{j}" x2="0" y2="1"><stop stop-color="#{top}"/><stop offset=".62" stop-color="#{sky}"/><stop offset="1" stop-color="#{low}"/></linearGradient><clipPath id="c{j}"><rect width="400" height="350" rx="14"/></clipPath></defs><g clip-path="url(#c{j})"><rect width="400" height="350" fill="url(#g{j})"/>')
 def path(d,c,op=1):out.append(f'<path d="{d}" fill="#{c}" opacity="{op}"/>')
 def circle(x,y,a,c,op=1):out.append(f'<circle cx="{x}" cy="{y}" r="{a}" fill="#{c}" opacity="{op}"/>')
 night='0c182b'
 for k in range(60):circle(r.randrange(400),r.randrange(140),r.choice([.7,1,1.3]),'fffada',.67)
 for rad,op in [(86,.08),(65,.17),(49,1)]:circle(297,124,rad,sun,op)
 if j==3:
  for i in range(80):
   x=i*5;y=67+35*math.sin(i*.09)
   path(f'M{x} {y}l6 2 16 -110h-7Z','60ffca',.1+.12*math.sin(i*.41)**2)
 for k,col in enumerate([far,low,night]):
  a=128+k*51
  coords=[(i*32,a+r.randint(-35,34)) for i in range(14)]
  path('M0 360L'+' '.join(f'{x} {y}' for x,y in coords)+'L420 360Z',col)
  if k==0:
   for i,(x,y) in enumerate(coords[1:-1],1):
    if y<coords[i-1][1] and y<coords[i+1][1]:
     path(f'M{x} {y}l18 {int(.56*(coords[i+1][1]-y))} -16 -5 -5 6 -3 -4 -10 4Z','fcd6c0',.72)
 for k in range(35):
  x=r.randrange(400);h=r.randrange(22,83);y=245-h
  path(f'M{x} {y}l-11 {h*.56}h6l-13 {h*.54}h36l-13 -{h*.54}h6Z',night)
 if j in [0,2,3]:
  for x in ([101,329] if j==3 else [110]):
   path(f'M{x-22} 217l20 -153h4l20 153h-7l-15 -122 -15 122Z',night)
   for k in range(5):
    y=80+k*25;w=k*3+4
    path(f'M{x-w} {y}h{w*2}v4h-{w*2}Z M{x-w} {y}l{2*w+2} 25h-4l-{2*w+2} -25Z',night)
   circle(x,63,9,'ff8766',.3);circle(x,63,4,'ffd189')
   if j==3:path('M100 82Q220 163 330 78Q220 167 100 85M193 127h26v17h-26Z',night)
   if j==2:path('M84 110h52v23H84ZM78 110l32 -17 32 17Z',night);path('M89 114h40v9H89Z',sun)
 if j==1:
  path('M83 212v-47l53 -32 74 26v55ZM167 158v-36h12v38Z',night)
  for x in [105,124,172]:path(f'M{x} 171h12v17h-12Z',sun)
 path('M0 274Q205 234 400 272V350H0Z',low)
 path('M0 306L175 263 400 276V350H0Z',night)
 out.append(f'<g transform="translate({32 if j==4 else 104} 0)">')
 path('M10 265V198L20 191H194L211 198L227 238V267H10Z','c95435')
 path('M9 249H226V259H9ZM10 199V194L20 188H197L207 195V199Z','ffb665')
 path('M10 230H216V236H10Z','ffdb96')
 for x in range(16,188,24):
  path(f'M{x} 204h19v22h-19Z','203347');path(f'M{x+2} 206h15l-14 10Z','67abb7')
 path('M190 204H208L218 227H190ZM124 204H151V265H124Z','132134')
 path('M127 207H137V232H127ZM139 207H148V232H139Z',sun)
 for x in [49,185]:circle(x,266,16,night);circle(x,266,7,'637281')
 circle(222,247,6,'ffefb3');path('M222 243L368 256V297L222 251Z','ffd777',.15)
 out.append('</g>')
 path('M0 318L400 293V350H0Z','081323')
 out.append('</g></g>')
Path('north/last_bus.svg').write_text(''.join(out)+'</svg>')
