"""Bake the eight wrapping material masks used in north/surface.gdshader.
Run with Python 3 and NumPy. No source images or external art needed.
"""
import math
import struct
from pathlib import Path
import zlib

import numpy as np

OUT = Path(__file__).parent / "north"
N = 512
rng = np.random.default_rng(250193)
y, x = np.mgrid[0:N, 0:N] / N


def noise(cols, rows=None, u=x, v=y):
    """Periodic, smooth-interpolated value noise in [-1, 1]."""
    rows = rows or cols
    lattice = rng.uniform(-1, 1, (rows, cols))
    i, j = np.floor(u * cols).astype(int), np.floor(v * rows).astype(int)
    a, b = u * cols - i, v * rows - j
    a, b = a*a*(3-2*a), b*b*(3-2*b)

    def stripe(row):
        return lattice[row % rows, i % cols]*(1-a) + lattice[row % rows, (i+1) % cols]*a

    return stripe(j)*(1-b) + stripe(j+1)*b


def chips(count, reach, slenderness):
    """Layer angular, lit shards with an opposing dark edge across tile borders."""
    mask = np.zeros((N, N))
    for _ in range(count):
        cx, cy = rng.integers(N, size=2)
        angle = rng.uniform(0, math.tau)
        cs, sn = math.cos(angle), math.sin(angle)
        radius = max(1, int(rng.exponential(reach))) + 1
        b, a = np.mgrid[-radius:radius+1, -radius:radius+1]
        u = (cs*a+sn*b)/radius
        v = (cs*b-sn*a)*slenderness/radius
        inside = (abs(v) + abs(u)*.83 < 1) & (u < .67)
        mask[(cy+b[inside]) % N, (cx+a[inside]) % N] += np.where(
            v[inside] < -.35, -.53, rng.uniform(-.47, .71))
    return mask


def bake(file, *layers):
    """Write raw, linear RGBA samples as PNG with one independent mask per channel."""
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag+data))

    masks = np.stack(layers, axis=2)
    pixels = np.clip((masks + .5)*255, 0, 255).astype('uint8')
    header = struct.pack(">2I5B", N, N, 8, 6, 0, 0, 0)
    scanlines = b''.join(b'\0'+row.tobytes() for row in pixels)
    (OUT / file).write_bytes(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', header)
        + chunk(b'IDAT', zlib.compress(scanlines, 9)) + chunk(b'IEND', b''))
    print(file, "channel contrast", pixels.std(axis=(0, 1)).round(1))


# A periodic field of eroded stones, with a lip along the cracks.
def grout(n,u,v):
    centers=rng.uniform(.14,.86,(n,n,2))
    i,j=np.floor(u*n).astype(int),np.floor(v*n).astype(int)
    best,second=10.,10.
    for a in (-1,0,1):
        for b in (-1,0,1):
            dx,dy=centers[(j+b)%n,(i+a)%n].transpose(2,0,1)
            d=np.hypot(u*n-i-a-dx,v*n-j-b-dy)
            second=np.minimum(second,np.maximum(best,d))
            best=np.minimum(best,d)
    return second-best

warp=.018*noise(6)+.0034*noise(33)
gap=grout(7,x+warp,y+.013*noise(8)+.002*noise(49))
pits=noise(32)+.6*noise(73)
stone=.27*noise(6)+.19*noise(21)+.1*noise(108)+.11*pits
stone+=(.16*np.exp(-((gap-.09)/.038)**2)-.39*np.exp(-(gap/.042)**2))*np.clip(.65+noise(5),0,1)
soil=.35*noise(6)+.23*noise(17)+.15*noise(53)+.062*noise(192)
soil+=.8*chips(1600,4,1.43)+.78*chips(460,8,3.1)
# Saw cuts and dark growth rings wrap around elongated knots.
u=x+.024*noise(6,3)+.007*noise(21,6)
knots=np.zeros_like(u)
for _ in range(7):
    dx=(x-rng.random()+.5)%1-.5
    dy=(y-rng.random()+.5)%1-.5
    r=(dx/.052)**2+(dy/.108)**2
    u+=1.75*dx*np.exp(-r)
    knots+=np.exp(-2*r)
wood=.24*noise(31,4,u)+.18*noise(118,11,u)+.11*noise(170,26,u)
wood-=.21*np.cos(math.tau*(23*u+.25*noise(8,3,u)))-.045
wood-=.48*knots+.24*(noise(65,6,u)>.63)
lichen=.36*noise(5)+.23*noise(11)+.18*noise(38)+.12*noise(96)+.08*chips(350,4,2)
bake('props.png',stone,soil,wood,lichen)
# Ripstop weave, rubbed paint, pebbled leather and directional fur.
stitch=np.maximum(np.cos(math.tau*7*x),np.cos(math.tau*7*y))
twill=.132*np.sin(math.tau*35*x)*np.sin(math.tau*35*y)+.089*np.sin(math.tau*(19*x-38*y))
twill+=.15*noise(13)+.061*noise(167)+.165*(stitch>.94)-.04
chips_mask=chips(880,11,9)
metal=.15*noise(12)+.128*noise(6,176)+.95*chips_mask
metal+=.32*(noise(26)+.51*noise(104)>.72)
leather=.215*noise(9)+.12*noise(47)+.1*noise(191)+.5*chips(800,4,2)
leather-=.16*(grout(49,x+.002*noise(99),y)<.1)
strand=x+.019*noise(5,6)+.011*np.sin(math.tau*3*y)
fur=.17*noise(22,6,strand)+.29*noise(86,11,strand)+.24*noise(194,27,strand)
bake('units.png',twill,metal,leather,fur)
