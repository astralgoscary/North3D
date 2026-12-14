from zipfile import ZipFile
from struct import unpack_from,pack_into
with ZipFile("build/north.apk") as src,ZipFile("build/typed.apk","w") as dst:
 for info in src.infolist():
  v=src.read(info)
  if info.filename=="AndroidManifest.xml":
   v=bytearray(v)
   def word(i):return unpack_from("<I",v,i)[0]
   def half(i):return unpack_from("<H",v,i)[0]
   off=8
   vi=iter([1,0x401000])
   while off<len(v):
    typ=half(off)
    length=word(off+4)
    if typ==0x180:ids=[word(a) for a in range(off+8,off+length,4)]
    if typ==0x102:
     start=off+16+half(off+24)
     for j in range(half(off+28)):
      a=start+j*half(off+26)
      idx=word(a+4)
      if idx>=len(ids):continue
      if ids[idx]==0x101028e and v[a+15]==3:
       assert j==1 and half(off+28)==3
       pack_into("<I",v,a+28,0xffffffff)
       v[a+35]=16
       pack_into("<I",v,a+36,next(vi))
       pack_into("<I",v,a+8,0xffffffff)
       v[a+15]=18
       pack_into("<I",v,a+16,0)
      if ids[idx]==0x101020c and word(a+16)==24:pack_into("<I",v,a+16,26)
    off+=length
  dst.writestr(info,v)
