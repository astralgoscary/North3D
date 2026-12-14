"""North 2.8 • draw each destination in a single indexed SVG."""
from random import Random
from pathlib import Path
import json
r=Random(280)
data=json.loads(Path('north/data.json').read_text())
pal=['376466 95dab2 fff4b4','295777 7ae3df cfffff','923f39 ffa55e fff0a0','445c90 a2dfff ffe8ff','562d58 f78477 ffda97','775386 e9a1bb ffeedd']
svg=['<svg xmlns="http://www.w3.org/2000/svg" width="2240" height="832"><defs>']
for i,p in enumerate(pal):
 a,b,c=p.split()
 svg.append(f'<linearGradient id="s{i}" x2="0" y2="1"><stop stop-color="#{a}"/><stop offset=".7" stop-color="#{b}"/></linearGradient>')
svg.append('<linearGradient id="mist"><stop stop-color="#0b171a"/><stop offset=".36" stop-color="#0b171a" stop-opacity=".93"/><stop offset=".7" stop-color="#0b171a" stop-opacity="0"/></linearGradient></defs>')
ink='0c191f'
def path(d,c=ink):svg.append(f'<path fill="#{c}" d="{d}"/>')
def box(x,y,w,h,c=ink):svg.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#{c}"/>')
def disc(x,y,s,c):svg.append(f'<circle cx="{x}" cy="{y}" r="{s}" fill="#{c}"/>')
def beam(x,y,u,v,w=2,c=ink):svg.append(f'<path stroke="#{c}" stroke-width="{w}" d="M{x} {y}L{u} {v}"/>')
def pine(x,y,h,c):
 for j in range(3):
  a=y-h+j*h//5;b=3+h*(j+2)//22
  path(f'M{x} {a}l{b} {h//2} -{b} -3 -{b} 3Z',c)
 box(x-1,y-h//4,2,h//4,c)
def home(x,y):
 box(x,y,42,23)
 path(f'M{x-5} {y+1}l15 -15h24l13 15Z')
 box(x+31,y-17,5,13)
 for q in [6,13,29]:box(x+q,y+5,4,7,'ffca62')
def mast(x,y):
 beam(x-13,87,x,y,4);beam(x+13,87,x,y,4)
 for j in range(3):
  z=j*3+4
  beam(x-z,y+15+j*12,x+z+2,y+27+j*12)
  beam(x+z,y+15+j*12,x-z-2,y+27+j*12)
 box(x-17,y+11,34,4);disc(x,y,3,'ff594e')
types='peak house camp works pump dome wolf flag tent market ruin flags tower depot fort scout house camp market house clinic fort depot works wind works ship tower depot dome dome works fort light peak peak works camp ship peak wind depot gem dome tower house house gem dome light peak peak works tower ship gem'.split()
for i,k in enumerate(types):
 theme=[0,2,3,4,2,1,0,3,1,2,4,5,5,3,0,2][i] if i<16 else data['zone'][i-16]
 hi,lo,sun=pal[theme].split()
 svg.append(f'<g transform="translate({i%7*320} {i//7*104})"><rect width="320" height="104" fill="url(#s{theme})"/>')
 disc(239+r.randrange(-9,12),39,29,sun)
 for _ in range(9):box(r.randint(120,260),r.randint(10,51),r.randint(11,54),1,lo)
 for j in range(2):
  svg.append(f'<g opacity="{.35+j*.32}">')
  path('M0 95' + ''.join(f'L{x} {r.randint(28,56)+j*19}' for x in range(0,321,16))+'V104H0Z',hi if not j else ink)
  for x in range(136,311,8):pine(x,82,r.randint(12,32),ink)
  svg.append('</g>')
 if k=='peak':
  path('M182 87L251 12L309 88Z');path('M215 51L251 12L277 46L255 32L260 47L245 34Z',sun)
 elif k in ('house','clinic','market'):
  home(213,67);home(244,54)
  if k=='clinic':box(260,38,5,16,sun);box(255,43,15,5,sun)
 elif k in ('tower','light'):
  if k=='tower':mast(251,10)
  else:path('M233 85L241 31H256L263 85ZM233 27L249 14L265 27Z');box(241,27,15,7,'fffad4')
 elif k in ('works','ruin','depot'):
  for j in range(4):
   h=r.randrange(22,54);x=213+j*18
   box(x,83-h,17,h)
   for y in range(87-h,74,8):box(x+4,y,6,3,r.choice([hi,sun]))
  if k=='works':box(256,15,8,57);box(269,25,7,55)
 elif k=='pump':
  path('M208 47L280 18L290 39L285 49L274 31L210 54Z');beam(230,84,248,37,5);beam(264,84,248,37,5);beam(284,43,284,89)
 elif k=='dome':
  disc(250,48,24,ink);box(220,51,60,29);box(226,54,48,3,sun);beam(250,10,250,40)
 elif k=='wolf':
  path('M230 86L239 55L218 52L210 42L231 36L246 20L246 33L263 14L261 45L286 88Z');disc(236,40,2,sun)
 elif k=='scout':
  path('M211 85L214 63L237 52L232 42L228 42Q228 10 251 15Q270 16 270 43L264 55L285 66L290 90Z');path('M230 39L258 36L249 45H235Z',lo)
 elif k in ('flag','flags','fort'):
  for x in ([247] if k=='flag' else [221,260]):
   beam(x,19,x,86,3);path(f'M{x} 20l32 6 -9 5 7 10 -30 -5Z','ba412c')
   box(x-9,48,18,36)
  box(214,60,54,24)
 elif k=='gem':
  for x,y in [(215,39),(235,9),(265,28)]:
   path(f'M{x} 85V{y+14}l15 -14 7 18V83Z');path(f'M{x} {y+14}l15 -14 -7 58Z',sun)
 elif k=='wind':
  for x,y in [(221,50),(268,34)]:
   beam(x,y,x,83,4)
   for u,v in [(0,-30),(25,16),(-25,16)]:beam(x,y,x+u,y+v,3)
 elif k=='ship':
  path('M198 61H266L295 52L280 81H218Z');box(224,42,30,28);box(234,18,3,39);box(228,46,20,4,sun)
 else:
  path('M197 85L235 35L269 41L294 84Z');path('M220 81L235 44L248 80Z','ffae54')
 path('M0 84L170 78L208 82L260 74L320 82V104H0Z')
 for x in [167,182,196,299,309]:pine(x,96,r.randrange(35,78),ink)
 for x,y in [(194,23),(207,17),(199,31)]:path(f'M{x} {y}l6 2 6 -4 -6 7Z')
 svg.append('<rect width="320" height="104" fill="url(#mist)"/></g>')
assert len(types)==56
Path('north/expeditions.svg').write_text(''.join(svg)+'</svg>')
