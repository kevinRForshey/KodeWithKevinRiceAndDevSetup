#!/usr/bin/env python3
"""KWK Catppuccin Mocha wallpaper generator — maximal eye-candy edition.

Usage: python3 mkwalls.py <logo.png> <out-dir> [W H] [style ...]
Styles: aurora circuit synthwave glyphs   (default: all)
Renders at 2x and downsamples for clean anti-aliasing. Deterministic (seeded).
"""
import sys, math, re, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

C = dict(rosewater=(245,224,220), flamingo=(242,205,205), pink=(245,194,231), mauve=(203,166,247),
         red=(243,139,168), maroon=(235,160,172), peach=(250,179,135), yellow=(249,226,175),
         green=(166,227,161), teal=(148,226,213), sky=(137,220,235), sapphire=(116,199,236),
         blue=(137,180,250), lavender=(180,190,254), text=(205,214,244), sub1=(186,194,222),
         sub0=(166,173,200), ov2=(147,153,178), ov1=(127,132,156), ov0=(108,112,134),
         surf2=(88,91,112), surf1=(69,71,90), surf0=(49,50,68), base=(30,30,46),
         mantle=(24,24,37), crust=(17,17,27))
F = "/usr/share/fonts/TTF/JetBrainsMonoNerdFont-%s.ttf"
SS = 2

def arr(c): return np.array(c, np.float32) / 255

def load_logo(path, color_a=C["text"], color_b=C["blue"]):
    """Recolor the hand-drawn KWK logo: black ink -> text, blue ink -> blue. Returns RGBA."""
    im = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    ink = np.clip(((1 - im.min(-1) / 255) - 0.18) / 0.62, 0, 1)
    t = np.clip((b - np.maximum(r, g) - 25) / 70, 0, 1)[..., None]
    rgb = arr(color_a) * (1 - t) + arr(color_b) * t
    out = np.dstack([rgb * 255, ink * 255]).astype(np.uint8)
    lg = Image.fromarray(out, "RGBA")
    return lg.crop(lg.getbbox())

def to_img(a):  # float HxWx3 -> PIL RGBA
    return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8), "RGB").convert("RGBA")

def vgrad(w, h, stops):
    """Vertical gradient from list of (pos, color)."""
    y = np.linspace(0, 1, h, dtype=np.float32)
    out = np.zeros((h, 3), np.float32)
    for (p0, c0), (p1, c1) in zip(stops, stops[1:]):
        m = (y >= p0) & (y <= p1)
        t = ((y[m] - p0) / max(p1 - p0, 1e-6))[:, None]
        out[m] = arr(c0) * (1 - t) + arr(c1) * t
    return np.broadcast_to(out[:, None, :], (h, w, 3)).copy()

def glow_blob(img, cx, cy, rad, color, alpha):
    w, h = img.size
    g = Image.new("RGBA", (w // 8, h // 8), (0, 0, 0, 0)); d = ImageDraw.Draw(g)
    r = rad / 8; d.ellipse([cx/8 - r, cy/8 - r, cx/8 + r, cy/8 + r], fill=(*color, alpha))
    img.alpha_composite(g.filter(ImageFilter.GaussianBlur(r * 0.5)).resize((w, h), Image.BICUBIC))

def dot_grid(img, step, rad, color, amax, falloff=(0.6, 0.8)):
    w, h = img.size; L = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(L)
    for y in range(step // 2, h, step):
        for x in range(step // 2, w, step):
            dist = math.hypot((x - w/2) / (w * falloff[0]), (y - h/2) / (h * falloff[1]))
            a = int(amax * max(0, 1 - dist) ** 1.1)
            if a > 2: d.ellipse([x - rad, y - rad, x + rad, y + rad], fill=(*color, a))
    img.alpha_composite(L)

def stars(img, n, ymax, rng, colors=("text", "lavender", "blue", "sky")):
    w, h = img.size; L = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(L)
    for _ in range(n):
        x, y = rng.uniform(0, w), rng.uniform(0, h * ymax) ** 1.0
        y = h * ymax * (rng.random() ** 1.6)
        r = rng.choice([0.8, 1, 1, 1.4, 2, 2.6]) * SS
        a = int(rng.uniform(60, 230) * (1 - y / (h * ymax)) ** 0.5)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(*C[rng.choice(colors)], a))
    img.alpha_composite(L.filter(ImageFilter.GaussianBlur(0.4 * SS)))
    img.alpha_composite(L.filter(ImageFilter.GaussianBlur(3 * SS)))  # twinkle halo

def place_logo(img, logo, cx, cy, height, glow=0.55, glow_color=C["blue"], blur=18):
    lg = logo.resize((round(logo.width * height / logo.height), int(height)), Image.LANCZOS)
    x, y = int(cx - lg.width / 2), int(cy - lg.height / 2)
    if glow:
        G = Image.new("RGBA", img.size, (0, 0, 0, 0))
        tint = Image.new("RGBA", lg.size, (*glow_color, 0))
        tint.putalpha(lg.getchannel("A").point(lambda v: int(v * glow)))
        G.alpha_composite(tint, (x, y))
        img.alpha_composite(G.filter(ImageFilter.GaussianBlur(blur * SS)))
    img.alpha_composite(lg, (x, y))
    return x, y, lg.width, lg.height

def tagline(img, cx, top, size=30, alpha=210, rule=150, backing=True):
    d = ImageDraw.Draw(img); f = ImageFont.truetype(F % "Light", size * SS)
    t = "K O D E   W I T H   K E V I N"; tw = d.textlength(t, font=f)
    if backing:
        B = Image.new("RGBA", img.size, (0, 0, 0, 0)); pad = 40 * SS
        ImageDraw.Draw(B).rounded_rectangle([cx - tw/2 - rule*SS - pad, top - size*SS*0.6, cx + tw/2 + rule*SS + pad, top + size*SS*1.9], 40*SS, fill=(*C["crust"], 200))
        img.alpha_composite(B.filter(ImageFilter.GaussianBlur(18 * SS))); d = ImageDraw.Draw(img)
    d.text((cx - tw / 2, top), t, font=f, fill=(*C["text"], alpha))
    my = top + size * 0.66 * SS
    for s in (-1, 1):
        a, b = cx + s * (tw / 2 + 30 * SS), cx + s * (tw / 2 + 30 * SS + rule * SS)
        d.line([(min(a, b), my), (max(a, b), my)], fill=(*C["blue"], 150), width=2 * SS)

def vignette(img, strength=0.55):
    w, h = img.size
    y, x = np.ogrid[-1:1:h * 1j, -1:1:w * 1j]
    v = np.clip(1 - strength * (x**2 * 0.6 + y**2) ** 1.2, 0, 1).astype(np.float32)
    a = np.asarray(img).astype(np.float32); a[..., :3] *= v[..., None]
    return Image.fromarray(a.astype(np.uint8), "RGBA")

def finish(img, W, H, rng):
    img = vignette(img)
    img = img.resize((W, H), Image.LANCZOS).convert("RGB")
    # tiny grain kills gradient banding
    a = np.asarray(img).astype(np.float32)
    a += np.random.default_rng(7).normal(0, 1.4, a.shape[:2])[..., None]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))

# ═════════════════════════════════════════════════════════════ AURORA ══
def aurora(W, H, logo, rng):
    w, h = W * SS, H * SS
    bg = vgrad(w, h, [(0, C["crust"]), (0.55, C["mantle"]), (1, C["base"])])
    x = np.linspace(0, 1, w, dtype=np.float32)[None, :]; y = np.linspace(0, 1, h, dtype=np.float32)[:, None]
    light = np.zeros((h, w, 3), np.float32)
    ribbons = [  # base y, amplitude, freq, phase, thickness, color-left, color-right, strength
        (0.50, 0.10, 0.9, 0.1, 0.30, "teal", "blue", 1.00),
        (0.40, 0.08, 1.4, 0.6, 0.24, "blue", "mauve", 0.85),
        (0.30, 0.06, 0.7, 0.3, 0.20, "mauve", "pink", 0.55),
        (0.60, 0.05, 1.8, 0.8, 0.12, "sky", "lavender", 0.55)]
    for y0, A, f, p, th, ca, cb, s in ribbons:
        c = y0 + A * np.sin(2*np.pi*(f*x + p)) + A*0.4*np.sin(2*np.pi*(2.7*f*x + p*3))
        d = (y - c) / th
        prof = np.where(d > 0, np.exp(-(d * 9) ** 2), np.exp(d * 2.2) * (1 + d * 0.3).clip(0, 1))
        streak = np.zeros_like(x)
        for k in range(6):
            fr = rng.uniform(40, 260); streak += np.sin(2*np.pi*(fr*x + rng.random()) + 3*np.sin(2*np.pi*(f*x*2+k)))
        streak = 0.30 + 0.70 * ((streak / 6 + 1) / 2) ** 2.0
        t = np.clip(x + 0.15*np.sin(2*np.pi*(x*1.3+p)), 0, 1)[..., None]
        col = arr(C[ca]) * (1 - t) + arr(C[cb]) * t
        hue_up = np.clip(-d, 0, 1)[..., None]           # tips drift toward mauve
        col = col * (1 - hue_up*0.5) + arr(C["mauve"]) * hue_up * 0.5
        light += (prof * streak * s)[..., None] * col
    bg = 1 - (1 - bg) * (1 - np.clip(light * 1.15, 0, 1))        # screen blend
    img = to_img(bg)
    stars(img, 900, 0.55, rng)
    # layered hills with rim light
    for k, (base, amp, col, rim) in enumerate([(0.74, 0.11, C["mantle"], C["blue"]), (0.86, 0.07, C["crust"], C["mauve"])]):
        pts = []; ph = rng.random() * 10
        for i in range(0, w + 40, 14):
            t = i / w
            yy = h * (base - amp * (0.6*abs(math.sin(t*5+ph)) + 0.3*abs(math.sin(t*17+ph*2)) + 0.12*abs(math.sin(t*61+ph)) + 0.04*rng.random()))
            pts.append((i, yy))
        L = Image.new("RGBA", (w, h)); d = ImageDraw.Draw(L)
        d.polygon(pts + [(w, h), (0, h)], fill=(*col, 255))
        R = Image.new("RGBA", (w, h)); dr = ImageDraw.Draw(R); dr.line(pts, fill=(*rim, 160), width=2*SS)
        img.alpha_composite(R.filter(ImageFilter.GaussianBlur(6*SS))); img.alpha_composite(L); img.alpha_composite(R)
    dot_grid(img, 44*SS, 1.4*SS, C["surf1"], 40, (0.7, 0.9))
    lx, ly, lw, lh = place_logo(img, logo, w*0.86, h*0.80, h*0.20, glow=0.7)
    return finish(img, W, H, rng)

# ════════════════════════════════════════════════════════════ CIRCUIT ══
def circuit(W, H, logo, rng):
    w, h = W * SS, H * SS; cx, cy = w / 2, h * 0.47
    img = to_img(vgrad(w, h, [(0, C["base"]), (1, C["crust"])]))
    glow_blob(img, cx, cy, h*0.55, C["blue"], 70); glow_blob(img, cx, cy, h*0.9, C["mauve"], 35)
    dot_grid(img, 40*SS, 1.5*SS, C["surf1"], 70)
    L = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(L)
    P = Image.new("RGBA", (w, h), (0, 0, 0, 0)); dp = ImageDraw.Draw(P)       # bright pulses
    dirs = [(1,0),(1,1),(0,1),(-1,1),(-1,0),(-1,-1),(0,-1),(1,-1)]
    pal = ["blue"]*4 + ["sapphire", "lavender", "lavender", "mauve", "teal", "sky"]
    R0 = h * 0.33; lw = 2 * SS
    for i in range(110):
        th = 2*math.pi*i/110 + rng.uniform(-0.01, 0.01)
        x, y = cx + R0*math.cos(th)*1.25, cy + R0*math.sin(th)
        di = round((math.atan2(math.sin(th), math.cos(th)*0.8)) / (math.pi/4)) % 8
        col = C[rng.choice(pal)]; a = rng.randint(70, 170)
        pts = [(x, y)]; seglen = rng.uniform(30, 120) * SS
        for s in range(rng.randint(3, 8)):
            dx, dy = dirs[di]; n = math.hypot(dx, dy)
            x += dx/n*seglen; y += dy/n*seglen; pts.append((x, y))
            if not (-50 < x < w+50 and -50 < y < h+50): break
            di = (di + rng.choice([-1, 1])) % 8 if s % 2 == 0 else (di + rng.choice([-1, 0, 1])) % 8
            # keep moving outward
            vx, vy = x - cx, y - cy; ddx, ddy = dirs[di]
            if vx*ddx + vy*ddy < 0: di = (di + 4) % 8
            seglen = rng.uniform(40, 220) * SS
        d.line(pts, fill=(*col, a), width=lw, joint="curve")
        ex, ey = pts[-1]; nr = rng.choice([5, 6, 8]) * SS
        if 0 < ex < w and 0 < ey < h:
            d.ellipse([ex-nr, ey-nr, ex+nr, ey+nr], outline=(*col, a+40), width=lw)
        sx, sy = pts[0]; d.ellipse([sx-3*SS, sy-3*SS, sx+3*SS, sy+3*SS], fill=(*col, a))
        if rng.random() < 0.28 and len(pts) > 2:       # a glowing data pulse on this trace
            k = rng.randint(0, len(pts) - 2); (ax, ay), (bx, by) = pts[k], pts[k+1]
            t0 = rng.uniform(0, 0.6); t1 = t0 + 0.35
            dp.line([(ax+(bx-ax)*t0, ay+(by-ay)*t0), (ax+(bx-ax)*t1, ay+(by-ay)*t1)], fill=(*col, 255), width=4*SS)
    img.alpha_composite(L.filter(ImageFilter.GaussianBlur(8*SS)))
    img.alpha_composite(L)
    img.alpha_composite(P.filter(ImageFilter.GaussianBlur(14*SS))); img.alpha_composite(P.filter(ImageFilter.GaussianBlur(4*SS)))
    img.alpha_composite(P)
    # HUD rings around the logo
    H_ = Image.new("RGBA", (w, h), (0, 0, 0, 0)); dh = ImageDraw.Draw(H_)
    for rr, col, a, wd, dash in [(R0*0.98, "surf2", 255, 2, None), (R0*0.90, "blue", 200, 3, (0, 70)),
                                 (R0*0.90, "mauve", 200, 3, (190, 250)), (R0*1.06, "ov0", 160, 1, None)]:
        box = [cx-rr, cy-rr, cx+rr, cy+rr]
        if dash: dh.arc(box, dash[0], dash[1], fill=(*C[col], a), width=wd*SS)
        else: dh.ellipse(box, outline=(*C[col], a), width=wd*SS)
    for k in range(120):                                       # tick dial
        t = 2*math.pi*k/120; r1 = R0*1.06; r2 = r1 + (14 if k % 10 == 0 else 6)*SS
        dh.line([(cx+r1*math.cos(t), cy+r1*math.sin(t)), (cx+r2*math.cos(t), cy+r2*math.sin(t))],
                fill=(*C["blue" if k % 10 == 0 else "surf2"], 220), width=2*SS)
    dh.ellipse([cx-R0*0.86, cy-R0*0.86, cx+R0*0.86, cy+R0*0.86], fill=(*C["crust"], 150))
    img.alpha_composite(H_.filter(ImageFilter.GaussianBlur(5*SS))); img.alpha_composite(H_)
    lx, ly, lw_, lh = place_logo(img, logo, cx, cy, R0*1.45, glow=0.75, blur=22)
    tagline(img, cx, cy + R0*1.06 + 40*SS, size=30)
    return finish(img, W, H, rng)

# ══════════════════════════════════════════════════════════ SYNTHWAVE ══
def synthwave(W, H, logo, rng):
    w, h = W * SS, H * SS; hz = h * 0.64; cx = w / 2
    sky = vgrad(w, h, [(0, C["crust"]), (0.30, C["mantle"]), (0.50, (58, 40, 80)),
                       (0.62, (120, 72, 110)), (0.64, (60, 40, 70)), (1, C["crust"])])
    img = to_img(sky)
    stars(img, 700, 0.5, rng)
    # sun
    R = h * 0.30; scy = hz - R * 0.42
    sun = vgrad(int(2*R), int(2*R), [(0, C["yellow"]), (0.45, C["peach"]), (0.75, C["red"]), (1, C["mauve"])])
    S = to_img(sun); m = Image.new("L", S.size, 0); dm = ImageDraw.Draw(m)
    dm.ellipse([0, 0, 2*R-1, 2*R-1], fill=255)
    for k in range(9):                                   # retro slits, thicker toward the bottom
        yy = R * (0.95 + k * 0.12) ; th = (2 + k * 2.6) * SS
        dm.rectangle([0, yy, 2*R, yy + th], fill=0)
    S.putalpha(m)
    glow_blob(img, cx, scy, R*1.9, C["pink"], 70); glow_blob(img, cx, scy, R*1.2, C["peach"], 70)
    img.alpha_composite(S, (int(cx - R), int(scy - R)))
    # dark KWK stamped into the sun
    dark = load_logo(sys.argv[1], C["crust"], C["mantle"])
    place_logo(img, dark, cx, scy - R*0.12, R*1.05, glow=0)
    # mountains
    for base, amp, col, rim, ph in [(0.60, 0.16, (36, 30, 54), C["mauve"], 1.0), (0.645, 0.09, C["mantle"], C["pink"], 4.0)]:
        pts = [(0, hz)]
        for i in range(0, w + 30, 30):
            t = i / w; edge = min(1, abs(t - 0.5) * 3.2) ** 1.3     # leave a valley for the sun
            n = 0.55*abs(math.sin(t*9+ph)) + 0.3*abs(math.sin(t*23+ph*2)) + 0.15*rng.random()
            pts.append((i, h*base + h*0.02 - h*amp*n*edge))
        pts += [(w, hz + 2), (0, hz + 2)]
        L = Image.new("RGBA", (w, h)); dl = ImageDraw.Draw(L); dl.polygon(pts, fill=(*col, 255))
        Rm = Image.new("RGBA", (w, h)); dr = ImageDraw.Draw(Rm); dr.line(pts[1:-2], fill=(*rim, 150), width=2*SS)
        img.alpha_composite(Rm.filter(ImageFilter.GaussianBlur(5*SS))); img.alpha_composite(L); img.alpha_composite(Rm)
    # floor + perspective grid
    Fl = Image.new("RGBA", (w, h)); df = ImageDraw.Draw(Fl); df.rectangle([0, hz, w, h], fill=(*C["crust"], 255))
    img.alpha_composite(Fl)
    G = Image.new("RGBA", (w, h), (0, 0, 0, 0)); dg = ImageDraw.Draw(G)
    for k in range(1, 15):
        t = (k / 14) ** 2.0; yy = hz + (h - hz) * t
        dg.line([(0, yy), (w, yy)], fill=(*C["mauve"], int(60 + 170 * t)), width=max(2, int(4 * t * SS)))
    for k in range(-24, 25):
        xb = cx + k * w / 14
        dg.line([(cx + k * w / 500, hz), (xb, h)], fill=(*C["blue"], 150), width=2*SS)
    fade = Image.linear_gradient("L").resize((w, h)).point(lambda v: 0 if v < hz/h*255 else min(255, int((v - hz/h*255) * 3.2)))
    G.putalpha(Image.fromarray(np.minimum(np.asarray(G.getchannel("A")), np.asarray(fade)).astype(np.uint8)))
    img.alpha_composite(G.filter(ImageFilter.GaussianBlur(7*SS))); img.alpha_composite(G)
    hl = Image.new("RGBA", (w, h)); dh = ImageDraw.Draw(hl); dh.line([(0, hz), (w, hz)], fill=(*C["pink"], 255), width=3*SS)
    img.alpha_composite(hl.filter(ImageFilter.GaussianBlur(10*SS))); img.alpha_composite(hl)
    tagline(img, cx, h * 0.90, size=26, alpha=230)
    return finish(img, W, H, rng)

# ═════════════════════════════════════════════════════════════ GLYPHS ══
CODE = """namespace KodeWithKevin;
public record Developer(string Name, string Theme);
var kevin = new Developer("Kevin", "Catppuccin Mocha");
builder.Services.AddControllers();
await app.RunAsync();
[HttpGet("/rice")]
public async Task<IActionResult> GetRice() => Ok("unixporn");
foreach (var line in code) await Ship(line);
Console.WriteLine("Hello from EndeavourOS!");
var palette = new[] { "#89b4fa", "#cba6f7", "#a6e3a1" };
if (coffee.IsEmpty) await Refill(coffee);
public static int Answer => 42;
using var scope = app.Services.CreateScope();
services.AddSingleton<IRice, CatppuccinRice>();
private readonly ILogger<Program> _logger;
return snippets.Where(s => s.IsBeautiful).ToList();
dotnet build -c Release && dotnet run
git commit -m "rice: more eye candy"
public interface IRice { Task ApplyAsync(); }
throw new NotImplementedException("sleep");""".splitlines()
KW = set("namespace public record var new await async foreach in if return using private readonly static int string throw interface class Task".split())
def tokens(line):
    for m in re.finditer(r'"[^"]*"|\w+|\s+|.', line):
        t = m.group()
        if t.startswith('"'): col = "green"
        elif t in KW: col = "mauve"
        elif t[:1].isupper(): col = "yellow"
        elif t.isdigit(): col = "peach"
        elif re.match(r"\w", t): col = "blue" if line[m.end():m.end()+1] == "(" else "text"
        elif t.strip(): col = "ov2"
        else: col = None
        yield t, col

def glyph_field(img, rng, cx, cy, avoid_scale=1.0, density=1.0):
    """Depth-of-field C# code layers + bokeh. Near layers avoid a box around (cx, cy)."""
    w, h = img.size
    for size, blur, amax, n, avoid in [(18, 3.5, 70, 60, 0), (26, 1.6, 120, 34, 0.30), (38, 0, 210, 12, 0.42)]:
        avoid *= avoid_scale; n = int(n * density)
        L = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(L)
        f = ImageFont.truetype(F % "Regular", size * SS)
        for _ in range(n):
            line = rng.choice(CODE); tw = d.textlength(line, font=f)
            for _try in range(30):
                x, y = rng.uniform(-tw*0.3, w - tw*0.7), rng.uniform(0, h - size*SS)
                if abs(x + tw/2 - cx) / w > avoid or abs(y - cy) / h > avoid * 1.4: break
            a = int(amax * rng.uniform(0.5, 1))
            for t, col in tokens(line):
                if col: d.text((x, y), t, font=f, fill=(*C[col], a))
                x += d.textlength(t, font=f)
        img.alpha_composite(L.filter(ImageFilter.GaussianBlur(blur * SS)) if blur else L)
    B = Image.new("RGBA", (w, h), (0, 0, 0, 0)); db = ImageDraw.Draw(B)      # bokeh
    for _ in range(int(55 * density)):
        r = rng.uniform(10, 70) * SS; x, y = rng.uniform(0, w), rng.uniform(0, h)
        col = C[rng.choice(["blue", "mauve", "teal", "lavender", "pink"])]
        db.ellipse([x-r, y-r, x+r, y+r], fill=(*col, rng.randint(14, 40)), outline=(*col, 60), width=SS)
    img.alpha_composite(B.filter(ImageFilter.GaussianBlur(3*SS)))

def glyph_backdrop(w, h, rng):
    img = to_img(vgrad(w, h, [(0, C["crust"]), (0.5, C["base"]), (1, C["crust"])]))
    glow_blob(img, w/2, h*0.46, h*0.6, C["blue"], 55); glow_blob(img, w*0.15, h*0.8, h*0.5, C["mauve"], 40)
    glow_blob(img, w*0.85, h*0.2, h*0.5, C["teal"], 30)
    return img

def frosted_card(img, box, radius=48, tint_alpha=120, border_alpha=110):
    """Blur what's behind `box`, tint it, add drop shadow + hairline border."""
    w, h = img.size; x0, y0, x1, y1 = map(int, box); r = radius * SS
    card = img.crop((x0, y0, x1, y1)).filter(ImageFilter.GaussianBlur(26*SS))
    m = Image.new("L", card.size, 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, card.width-1, card.height-1], r, fill=255)
    card.alpha_composite(Image.new("RGBA", card.size, (*C["crust"], tint_alpha))); card.putalpha(m)
    sh = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(sh).rounded_rectangle([x0, y0 + 20*SS, x1, y1 + 20*SS], r, fill=(0, 0, 0, 140))
    img.alpha_composite(sh.filter(ImageFilter.GaussianBlur(30*SS)))
    img.alpha_composite(card, (x0, y0))
    bd = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(bd).rounded_rectangle([x0, y0, x1, y1], r, outline=(*C["blue"], border_alpha), width=2*SS)
    img.alpha_composite(bd)

def glyphs_canvas(W, H, logo, rng):
    """Glyphs scene at render scale (2x), before finish()."""
    w, h = W * SS, H * SS; cx, cy = w / 2, h * 0.46
    img = glyph_backdrop(w, h, rng)
    glyph_field(img, rng, cx, cy)
    cw = ch = h * 0.80
    frosted_card(img, (cx-cw/2, cy-ch/2, cx+cw/2, cy+ch/2))
    place_logo(img, logo, cx, cy - ch*0.07, ch*0.62, glow=0.7)
    tagline(img, cx, cy + ch*0.30, size=24, rule=60, backing=False)
    return img

def glyphs(W, H, logo, rng):
    return finish(glyphs_canvas(W, H, logo, rng), W, H, rng)

STYLES = dict(aurora=aurora, circuit=circuit, synthwave=synthwave, glyphs=glyphs)

if __name__ == "__main__":
    src, out = sys.argv[1], sys.argv[2]
    rest = sys.argv[3:]
    W, H = (int(rest[0]), int(rest[1])) if len(rest) >= 2 and rest[0].isdigit() else (2560, 1080)
    names = [a for a in rest if a in STYLES] or list(STYLES)
    logo = load_logo(src)
    for n in names:
        im = STYLES[n](W, H, logo, random.Random(sum(map(ord, n)) + 11))
        p = f"{out}/kwk-{n}-{W}x{H}.png"; im.save(p, optimize=True); print(p)
