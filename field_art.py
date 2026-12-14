from math import sin,cos,pi
from pathlib import Path
from random import Random
r=Random(271)
def save(name,wh,s):
 w,h=wh
 Path('north/'+name+'.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}">'+s+'</svg>')
s=''
for cx,cy in [(130,520),(920,62),(1280,820)]:
 for j in range(1,33):
  points=[]
  for i in range(111):
   a=2*pi*i/110
   b=j*19*(1+.15*sin(a*3+j*.06)+.07*cos(7*a)+.024*sin(15*a+j*.28))
   points.append(f'{cx+1.29*b*cos(a):.1f},{cy+.86*b*sin(a):.1f}')
  s+=f'<polyline fill="none" stroke="#ffffff" stroke-width="{1.9 if j%5==0 else 1}" points="{" ".join(points)}"/>'
save('isobars',(1440,720),s)
s=''
def path(d,c):return f'<path d="{d}" fill="#{c}"/>'
def rect(x,y,w,h,c):return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#{c}"/>'
def line(x,y,u,v,c,w=3):return f'<path d="M{x} {y}L{u} {v}" fill="none" stroke="#{c}" stroke-width="{w}"/>'
def circle(x,y,d,c):return f'<circle cx="{x}" cy="{y}" r="{d}" fill="#{c}"/>'
for k,(hi,lo,sun) in enumerate([('155254','87e5c1','fff1b3'),('924638','ffb26a','ffecad'),('304f80','8dd4fe','defbff'),('583c72','e097aa','ffe2cb')]):
 dark='07181e'
 s+=f'<g transform="translate({480*k} 0)"><defs><clipPath id="c{k}"><rect width="480" height="144" rx="20"/></clipPath><linearGradient id="sky{k}" x2="0" y2="1"><stop stop-color="#{hi}"/><stop offset="1" stop-color="#{lo}"/></linearGradient><linearGradient id="fade{k}"><stop stop-color="#07171c"/><stop offset="1" stop-color="#07171c" stop-opacity="0"/></linearGradient></defs><g clip-path="url(#c{k})"><rect width="480" height="144" fill="url(#sky{k})"/>'
 for i in range(28):s+=circle(r.randrange(190,480),r.randrange(70),r.choice([1,2]),sun)
 s+=circle(354,69,46,sun)
 for j in range(2):
  points=' '.join(f'{i*30},{r.randrange(48,95)+j*26}' for i in range(17))
  s+=path('M0 144 L'+points+' L480 144Z',hi if j==0 else '193337')
 if k==0:
  s+=path('M175 140L306 30L349 78L387 51L480 126V150H175Z','19454b')
  s+=path('M252 75L306 30L349 78L319 62L308 75L294 56Z M360 71L387 51L418 76L392 68L382 76Z','dcfff0')
 if k==1:
  s+=rect(269,82,144,50,dark)+path('M250 87 L300 47 H369 L430 87Z',dark)
  for i in range(4):s+=rect(287+i*30,92,16,15,sun)
  s+=rect(375,38,11,33,dark)+line(343,75,343,13,dark,4)+line(329,25,357,25,dark)
 if k==2:
  s+=path('M235 147L273 113L313 101L304 67L319 30L351 19L382 39L396 71L375 104L413 118L442 147Z',dark)
  s+=path('M310 65L327 36L352 26L378 45L385 69L357 54Z','416582')
  s+=path('M320 72L370 67L365 82L332 87Z',lo)
  s+=path('M295 112L332 137L321 141L278 122Z M379 115L352 140L369 140L395 121Z',lo)
 if k==3:
  for side in [-1,1]:
   s+=line(350+side*39,140,350,18,dark,7)
   for i in range(3):s+=line(350+side*(10+i*8),55+i*24,350-side*(18+i*8),79+i*24,dark,4)
   for d in [24,39,54]:s+=f'<path d="M{350+side*d*.8} {35-d*.62}q{side*d*.46} {d*.62} 0 {d*1.24}" stroke="#{sun}" stroke-width="3" fill="none"/>'
  s+=circle(350,35,9,'f76646')
 for i in range(18):
  x=r.choice([r.randrange(244),r.randrange(427,480)])
  h=r.randrange(38,119)
  for j in range(3):
   y=138-h+j*h*.25
   s+=path(f'M{x} {y}l{-h*.19} {h*.5}h{h*.38}Z',dark)
 s+=path('M0 128L120 123L320 130L480 119V144H0Z',dark)
 s+=f'<rect width="311" height="144" fill="url(#fade{k})"/></g></g>'
save('horizons',(1920,144),s)
