import zlib, struct, math, os
S=1024
def chunk(t,d):
    c=struct.pack(">I",len(d))+t+d
    return c+struct.pack(">I",zlib.crc32(t+d)&0xffffffff)
rows=[]
for y in range(S):
    row=bytearray([0])
    for x in range(S):
        # wood-ish background
        r,g,b=222,184,135
        v=int(14*math.sin((x+y*0.35)/28.0))
        r+=v; g+=v//2
        # transparent bag rounded rect
        if 212<x<812 and 150<y<900:
            r,g,b=245,240,228
        # egg yolk
        d=math.hypot(x-512,y-540)
        if d<230:
            r,g,b=247,148,30
        if d<150:
            r,g,b=255,176,66
        # shell fragments
        if 300<x<430 and 300<y<380 and (x+y)%3:
            r,g,b=94,160,140
        if 600<x<730 and 700<y<780 and (x-y)%3:
            r,g,b=94,160,140
        row+=bytes((max(0,min(255,r)),max(0,min(255,g)),max(0,min(255,b))))
    rows.append(bytes(row))
png=b"\x89PNG\r\n\x1a\n"
png+=chunk(b"IHDR",struct.pack(">IIBBBBB",S,S,8,2,0,0,0))
png+=chunk(b"IDAT",zlib.compress(b"".join(rows),6))
png+=chunk(b"IEND",b"")
os.makedirs("Assets.xcassets/AppIcon.appiconset",exist_ok=True)
open("Assets.xcassets/AppIcon.appiconset/icon-1024.png","wb").write(png)
print("icon written",len(png))
