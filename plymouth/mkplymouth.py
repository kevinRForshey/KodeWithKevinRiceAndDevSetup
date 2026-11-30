#!/usr/bin/env python3
"""Build the KWK Plymouth boot-splash theme (Glyphs style, Catppuccin Mocha).

Usage: python3 mkplymouth.py <logo.png> <out-dir>
Writes a complete Plymouth "script" theme into <out-dir> (kwk.plymouth, kwk.script, PNGs)
plus preview-*.png renders (not installed).
"""
import sys, os, math, random, shutil
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "wallpapers"))
from mkwalls import *  # noqa: F401,F403

W, H = 2560, 1080
LOGO_H = 380           # logo height on screen (px)
RING_R = 285           # spinner radius
RING_FRAMES = 60
LINES = {              # typed line per Plymouth mode
    "boot":     "await Kernel.BootAsync();",
    "shutdown": "await Kernel.ShutdownAsync();",
    "reboot":   "await Kernel.RebootAsync();",
    "updates":  "await Pacman.UpgradeAsync();",
}
here = os.path.dirname(os.path.abspath(__file__))

def save(img, out, name, scale=SS):
    if scale != 1: img = img.resize((img.width // scale, img.height // scale), Image.LANCZOS)
    img.save(os.path.join(out, name), optimize=True)
    return img

CY = 0.42

def field(img, rng, ex):
    """Code layers + bokeh like the Glyphs wallpaper, but nothing crosses the exclusion box."""
    w, h = img.size; X0, Y0, X1, Y1 = ex
    for size, blur, amax, n in [(18, 3.5, 70, 70), (26, 1.6, 120, 34), (38, 0, 200, 12)]:
        L = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(L)
        f = ImageFont.truetype(F % "Regular", size * SS)
        placed = 0
        for _ in range(n * 40):
            if placed >= n: break
            line = rng.choice(CODE); tw = d.textlength(line, font=f); th = size * SS * 1.3
            x, y = rng.uniform(-tw * 0.3, w - tw * 0.7), rng.uniform(0, h - th)
            if x < X1 and x + tw > X0 and y < Y1 and y + th > Y0: continue
            placed += 1; a = int(amax * rng.uniform(0.5, 1))
            for t, col in tokens(line):
                if col: d.text((x, y), t, font=f, fill=(*C[col], a))
                x += d.textlength(t, font=f)
        img.alpha_composite(L.filter(ImageFilter.GaussianBlur(blur * SS)) if blur else L)
    B = Image.new("RGBA", (w, h), (0, 0, 0, 0)); db = ImageDraw.Draw(B)
    for _ in range(45):
        r = rng.uniform(10, 70) * SS; x, y = rng.uniform(0, w), rng.uniform(0, h)
        col = C[rng.choice(["blue", "mauve", "teal", "lavender", "pink"])]
        db.ellipse([x-r, y-r, x+r, y+r], fill=(*col, rng.randint(14, 40)), outline=(*col, 60), width=SS)
    img.alpha_composite(B.filter(ImageFilter.GaussianBlur(3*SS)))

def background(out):
    rng = random.Random(4242)
    w, h = W * SS, H * SS
    img = glyph_backdrop(w, h, rng)
    field(img, rng, (w / 2 - 470 * SS, h * CY - 360 * SS, w / 2 + 470 * SS, h * CY + 480 * SS))
    # dark well behind the logo so the ring pops
    well = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    r = (RING_R + 140) * SS; cx, cy = w / 2, h * CY
    ImageDraw.Draw(well).ellipse([cx - r, cy - r, cx + r, cy + r], fill=(*C["crust"], 170))
    img.alpha_composite(well.filter(ImageFilter.GaussianBlur(70 * SS)))
    return finish(img, W, H, rng)

def logo_img(logo):
    pad = 80
    s = (LOGO_H + 2 * pad) * SS
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    place_logo(img, logo, s / 2, s / 2, LOGO_H * SS, glow=0.75, blur=14)
    return img

def halo_img():
    s = (RING_R * 2 + 300) * SS
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    glow_blob(img, s / 2, s / 2, RING_R * 1.15 * SS, C["blue"], 120)
    glow_blob(img, s / 2, s / 2, RING_R * 0.7 * SS, C["mauve"], 60)
    return img

def lerp(a, b, t): return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

def ring_frames(out):
    s = (RING_R * 2 + 80) * SS; c = s / 2; R = RING_R * SS
    # faint track
    track = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    ImageDraw.Draw(track).ellipse([c - R, c - R, c + R, c + R], outline=(*C["surf1"], 150), width=3 * SS)
    for k in range(RING_FRAMES):
        head = k / RING_FRAMES * 2 * math.pi
        L = Image.new("RGBA", (s, s), (0, 0, 0, 0)); d = ImageDraw.Draw(L)
        n = 140; tail = math.radians(200)
        for i in range(n):                       # comet: tail -> head
            t = i / (n - 1)
            a = head - tail * (1 - t)
            col = lerp(C["mauve"], C["blue"], min(1, t * 1.6)) if t < 0.85 else lerp(C["blue"], C["sky"], (t - .85) / .15)
            wdt = (1.5 + 5.5 * t ** 1.5) * SS
            x, y = c + R * math.cos(a), c + R * math.sin(a)
            d.ellipse([x - wdt, y - wdt, x + wdt, y + wdt], fill=(*col, int(255 * t ** 1.3)))
        hx, hy = c + R * math.cos(head), c + R * math.sin(head)
        G = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        ImageDraw.Draw(G).ellipse([hx - 16*SS, hy - 16*SS, hx + 16*SS, hy + 16*SS], fill=(*C["sky"], 200))
        img = track.copy()
        img.alpha_composite(L.filter(ImageFilter.GaussianBlur(6 * SS)))   # bloom
        img.alpha_composite(G.filter(ImageFilter.GaussianBlur(12 * SS)))
        img.alpha_composite(L)
        ImageDraw.Draw(img).ellipse([hx - 4*SS, hy - 4*SS, hx + 4*SS, hy + 4*SS], fill=(*C["text"], 255))
        save(img, out, f"ring-{k:02d}.png")

def wordmark(out):
    w, h = 900 * SS, 70 * SS
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    tagline(img, w / 2, 14 * SS, size=24, rule=90, backing=False)
    return save(img, out, "wordmark.png")

FONT_PX = 26
OFFS = {}
def code_line(out, mode, line):
    """Pill with prompt + progressively typed C#: code-<mode>-NN.png (0..len)."""
    f = ImageFont.truetype(F % "Regular", FONT_PX * SS)
    fb = ImageFont.truetype(F % "Bold", FONT_PX * SS)
    prompt = "❯ "  # ❯
    probe = ImageDraw.Draw(Image.new("RGBA", (1, 1)))
    full_w = probe.textlength(prompt, font=fb) + probe.textlength(line, font=f) + 30 * SS
    w, h = int(full_w + 80 * SS), 64 * SS
    offs = []
    for n in range(len(line) + 1):
        img = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
        x, y = 40 * SS, h / 2 - FONT_PX * SS * 0.68
        d.text((x, y), prompt, font=fb, fill=(*C["green"], 255)); x += d.textlength(prompt, font=fb)
        shown = line[:n]; pos = 0
        for t, col in tokens(line):
            if pos >= n: break
            part = t[: n - pos]; pos += len(t)
            if col: d.text((x, y), part, font=f, fill=(*C[col], 255))
            x += d.textlength(part, font=f)
        offs.append(round(x / SS + 4))
        save(img, out, f"code-{mode}-{n:02d}.png")
    OFFS[mode] = offs
    return len(line), w // SS

def cursor(out):
    img = Image.new("RGBA", (14 * SS, 30 * SS), (*C["blue"], 255))
    save(img, out, "cursor.png")

def pill(out, width):
    w, h = (width + 20) * SS, 64 * SS
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, w - 1, h - 1], h / 2, fill=(*C["crust"], 190), outline=(*C["surf1"], 220), width=2 * SS)
    save(img, out, "pill.png")

def password_assets(out):
    w, h = 560 * SS, 150 * SS
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, w - 1, h - 1], 28 * SS, fill=(*C["mantle"], 235), outline=(*C["blue"], 200), width=2 * SS)
    fl = ImageFont.truetype(F % "Regular", 34 * SS)
    d.text((32 * SS, h / 2 - 22 * SS), "", font=fl, fill=(*C["mauve"], 255))  # nf lock
    d.rounded_rectangle([90 * SS, h / 2 - 28 * SS, w - 30 * SS, h / 2 + 28 * SS], 14 * SS, fill=(*C["surf0"], 255))
    save(img, out, "entry.png")
    b = Image.new("RGBA", (18 * SS, 18 * SS), (0, 0, 0, 0))
    ImageDraw.Draw(b).ellipse([0, 0, 18 * SS - 1, 18 * SS - 1], fill=(*C["blue"], 255))
    save(b, out, "bullet.png")

def preview(out, mode, logo_s, n_typed, frame):
    bg = Image.open(os.path.join(out, "background.png")).convert("RGBA")
    def put(name, cx, cy, op=1.0):
        im = Image.open(os.path.join(out, name)).convert("RGBA")
        if op < 1: im.putalpha(im.getchannel("A").point(lambda v: int(v * op)))
        bg.alpha_composite(im, (int(cx - im.width / 2), int(cy - im.height / 2)))
    cx, cy = W / 2, H * CY
    put("halo.png", cx, cy, 0.8); put(f"ring-{frame:02d}.png", cx, cy); put("logo.png", cx, cy)
    put("wordmark.png", cx, cy + RING_R + 60)
    put("pill.png", cx, cy + RING_R + 140)
    pill_w = Image.open(os.path.join(out, "pill.png")).width
    im = Image.open(os.path.join(out, f"code-{mode}-{n_typed:02d}.png"))
    x0 = cx - pill_w / 2 + 10
    bg.alpha_composite(im.convert("RGBA"), (int(x0), int(cy + RING_R + 140 - im.height / 2)))
    return bg.convert("RGB")

if __name__ == "__main__":
    src, out = sys.argv[1], sys.argv[2]
    os.makedirs(out, exist_ok=True)
    for fn in os.listdir(out):
        if fn.endswith(".png"): os.remove(os.path.join(out, fn))
    logo = load_logo(src)
    background(out).save(os.path.join(out, "background.png"), optimize=True)
    save(logo_img(logo), out, "logo.png"); save(halo_img(), out, "halo.png")
    ring_frames(out); wordmark(out); cursor(out); password_assets(out)
    widths = {m: code_line(out, m, l) for m, l in LINES.items()}
    pill(out, max(w for _, w in widths.values()))
    shutil.copy(os.path.join(here, "kwk.plymouth"), os.path.join(out, "kwk.plymouth"))
    tbl = "".join(f'cur_off["{m}" + {i}] = {o};\n' for m, offs in OFFS.items() for i, o in enumerate(offs))
    scr = open(os.path.join(here, "kwk.script")).read().replace("#@OFFSETS@\n", tbl)
    open(os.path.join(out, "kwk.script"), "w").write(scr)
    pv = os.path.join(here, "build"); os.makedirs(pv, exist_ok=True)
    preview(out, "boot", None, len(LINES["boot"]), 8).save(os.path.join(pv, "preview-boot.jpg"), quality=90)
    preview(out, "shutdown", None, 12, 40).save(os.path.join(pv, "preview-shutdown.jpg"), quality=90)
    print("theme ->", out, "| previews ->", pv)
    print({m: n for m, (n, _) in widths.items()})
