#!/usr/bin/env python3
"""Build the KWK Catppuccin Mocha GRUB theme assets.
Usage: python3 mkgrub.py <source-logo.png> <theme-dir> [W H]"""
import sys, math
from PIL import Image, ImageDraw, ImageFilter, ImageFont

src, out = sys.argv[1], sys.argv[2]
W, H = (int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else (2560, 1080)
SS = 2
w, h = W * SS, H * SS

BASE=(0x1e,0x1e,0x2e); MANTLE=(0x18,0x18,0x25); CRUST=(0x11,0x11,0x1b); TEXT=(0xcd,0xd6,0xf4)
SUB0=(0xa6,0xad,0xc8); BLUE=(0x89,0xb4,0xfa); MAUVE=(0xcb,0xa6,0xf7); SURF0=(0x31,0x32,0x44)
SURF1=(0x45,0x47,0x5a); OVER=(0x6c,0x70,0x86)
NF = "/usr/share/fonts/TTF/JetBrainsMonoNerdFont-Regular.ttf"
NF_LIGHT = "/usr/share/fonts/TTF/JetBrainsMonoNerdFont-Light.ttf"

# ── recolored logo, full resolution ─────────────────────────────────────
im = Image.open(src).convert("RGB"); px = im.load()
logo = Image.new("RGBA", im.size, (0,0,0,0)); lp = logo.load()
for y in range(im.height):
    for x in range(im.width):
        r,g,b = px[x,y]
        ink = max(0.0, ((1 - min(r,g,b)/255) - 0.18) / 0.62)
        if ink <= 0: continue
        t = max(0.0, min(1.0, (b - max(r,g) - 25) / 70))
        c = tuple(round(TEXT[i] + (BLUE[i]-TEXT[i])*t) for i in range(3))
        lp[x,y] = (*c, round(min(1,ink)*255))
logo = logo.crop(logo.getbbox())

# ── background ──────────────────────────────────────────────────────────
bg = Image.new("RGB", (w,h)); d = ImageDraw.Draw(bg)
for y in range(h):
    t = y/h
    d.line([(0,y),(w,y)], fill=tuple(round(BASE[i]+(CRUST[i]-BASE[i])*t*0.6) for i in range(3)))
bg = bg.convert("RGBA")
cx, cy = int(w*0.28), int(h*0.46)          # logo sits left; menu goes on the right

for color, rad, a, ox in [(MAUVE, 820, 34, 0), (BLUE, 520, 52, 0), (BLUE, 700, 18, int(w*0.43))]:
    g = Image.new("RGBA", (w//4, h//4), (0,0,0,0)); gd = ImageDraw.Draw(g)
    r = rad//4; c = ((cx+ox)//4, cy//4)
    gd.ellipse([c[0]-r, c[1]-r, c[0]+r, c[1]+r], fill=(*color, a))
    bg.alpha_composite(g.filter(ImageFilter.GaussianBlur(r*0.5)).resize((w,h), Image.BICUBIC))

grid = Image.new("RGBA", (w,h), (0,0,0,0)); gd = ImageDraw.Draw(grid)
step = 44*SS; rr = 1.6*SS
for y in range(step//2, h, step):
    for x in range(step//2, w, step):
        dist = math.hypot((x-w/2)/(w*0.6), (y-h/2)/(h*0.8))
        a = int(60*max(0, 1-dist)**1.1)
        if a > 2: gd.ellipse([x-rr,y-rr,x+rr,y+rr], fill=(*SURF1, a))
bg.alpha_composite(grid)

# circuit traces running from the logo to the left edge
tr = Image.new("RGBA", (w,h), (0,0,0,0)); td = ImageDraw.Draw(tr)
lw, node = 3*SS, 9*SS
for dy, jog, col in [(-250, -60, BLUE), (-110, 50, OVER), (100, -50, OVER), (240, 60, BLUE)]:
    x0 = cx - 380*SS; y0 = cy + dy*SS
    pts = [(x0,y0), (x0-40*SS,y0), (x0-40*SS-abs(jog)*SS, y0+jog*SS), (60*SS, y0+jog*SS)]
    td.line(pts, fill=(*col, 60), width=lw, joint="curve")
    x,y = pts[-1]; td.ellipse([x-node,y-node,x+node,y+node], outline=(*col, 60), width=lw)
bg.alpha_composite(tr.filter(ImageFilter.GaussianBlur(0.6*SS)))

LH = 600*SS
lg = logo.resize((round(logo.width*LH/logo.height), LH), Image.LANCZOS)
lx, ly = cx - lg.width//2, cy - lg.height//2
glow = Image.new("RGBA", (w,h), (0,0,0,0))
tint = Image.new("RGBA", lg.size, (*BLUE, 0)); tint.putalpha(lg.getchannel("A").point(lambda v: v*0.55))
glow.alpha_composite(tint, (lx, ly))
bg.alpha_composite(glow.filter(ImageFilter.GaussianBlur(18*SS)))
bg.alpha_composite(lg, (lx, ly))

dr = ImageDraw.Draw(bg)
f1 = ImageFont.truetype(NF_LIGHT, 38*SS)
t1 = "K O D E   W I T H   K E V I N"
tw = dr.textlength(t1, font=f1); ty = ly + lg.height + 40*SS
dr.text((cx-tw/2, ty), t1, font=f1, fill=(*TEXT, 210))
my = ty + 25*SS
dr.line([(cx-tw/2-170*SS, my), (cx-tw/2-36*SS, my)], fill=(*BLUE, 150), width=2*SS)
dr.line([(cx+tw/2+36*SS, my), (cx+tw/2+170*SS, my)], fill=(*BLUE, 150), width=2*SS)
f2 = ImageFont.truetype(NF_LIGHT, 22*SS)
t2 = "In the beginning was the Word.  — John 1:1"
tw2 = dr.textlength(t2, font=f2)
dr.text((cx-tw2/2, ty + 72*SS), t2, font=f2, fill=(*SUB0, 140))

vig = Image.new("L", (w//8, h//8), 0); vd = ImageDraw.Draw(vig)
vd.ellipse([-w//32, -h//24, w//8+w//32, h//8+h//24], fill=255)
vig = vig.filter(ImageFilter.GaussianBlur(40)).resize((w,h), Image.BICUBIC)
bg = Image.composite(bg, Image.new("RGBA", (w,h), (*CRUST,255)), vig.point(lambda v: 110 + v*145//255))
bg.convert("RGB").resize((W,H), Image.LANCZOS).save(f"{out}/background.png", optimize=True)

# ── 9-slice pixmaps ─────────────────────────────────────────────────────
def nine_slice(prefix, r, fill, border=None, bw=0, size=None):
    S = 4  # supersample
    n = size or (2*r + 8)
    big = Image.new("RGBA", (n*S, n*S), (0,0,0,0)); bd = ImageDraw.Draw(big)
    bd.rounded_rectangle([0, 0, n*S-1, n*S-1], radius=r*S, fill=fill,
                         outline=border, width=bw*S if border else 0)
    img = big.resize((n, n), Image.LANCZOS)
    m = n - r
    boxes = {"nw":(0,0,r,r), "n":(r,0,m,r), "ne":(m,0,n,r),
             "w":(0,r,r,m), "c":(r,r,m,m), "e":(m,r,n,m),
             "sw":(0,m,r,n), "s":(r,m,m,n), "se":(m,m,n,n)}
    for k, b in boxes.items():
        img.crop(b).save(f"{out}/{prefix}_{k}.png")

nine_slice("menu", 22, (*MANTLE, 215), (*BLUE, 110), 2)       # boot menu panel
nine_slice("terminal_box", 14, (*CRUST, 240), (*SURF1, 255), 2)
nine_slice("select", 12, (*BLUE, 255))                          # highlighted entry
nine_slice("scroll_thumb", 4, (*BLUE, 200), size=12)

# ── entry icons (Nerd Font glyphs) ──────────────────────────────────────
icons = {"endeavouros":("", BLUE), "arch":("", BLUE), "gnu-linux":("", TEXT),
         "linux":("", TEXT), "gnu":("", TEXT), "os":("", TEXT),
         "windows":("", BLUE), "efi":("", SUB0), "uefi":("", SUB0),
         "recovery":("\U000f0bd9", (0xf9,0xe2,0xaf)), "memtest":("", SUB0),
         "submenu":("", MAUVE)}
fi = ImageFont.truetype(NF, 104)
for name, (glyph, col) in icons.items():
    ic = Image.new("RGBA", (128,128), (0,0,0,0)); idr = ImageDraw.Draw(ic)
    bb = idr.textbbox((0,0), glyph, font=fi)
    idr.text(((128-(bb[2]-bb[0]))/2-bb[0], (128-(bb[3]-bb[1]))/2-bb[1]), glyph, font=fi, fill=(*col,255))
    ic.resize((48,48), Image.LANCZOS).save(f"{out}/icons/{name}.png")
print("assets written to", out)
