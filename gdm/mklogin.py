#!/usr/bin/env python3
"""Build KWK login-screen (GDM) assets in the Glyphs style.

Usage: python3 mklogin.py <logo.png> <out-dir>
Writes:
  kwk-login.png      5120x1080 GDM stage background (left = primary monitor with the
                     login dialog in the middle, right = second monitor)
  kwk-avatar.png     512x512 account picture
  kwk-wordmark.png   logo + "KODE WITH KEVIN" (GDM shows it 48px tall under the dialog)
"""
import sys, os, random
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "wallpapers"))
from mkwalls import *  # noqa: F401,F403  (C, SS, helpers, glyph_* ...)

MON_W, MON_H = 2560, 1080

LOGIN_CS = [
    "using KodeWithKevin;",
    "",
    "var user = await Gdm.PromptAsync();",
    "if (await user.AuthenticateAsync())",
    "{",
    "    Theme.Apply(Catppuccin.Mocha);",
    "    await Session.StartAsync(\"GNOME\");",
    "}",
    "",
    "// In the beginning was the Word.",
    "//                      — John 1:1",
]

def code_window(img, box, title="Login.cs"):
    x0, y0, x1, y1 = box
    frosted_card(img, box, radius=28, tint_alpha=150, border_alpha=120)
    d = ImageDraw.Draw(img)
    # title bar
    bar = 56 * SS
    d.line([(x0 + 2*SS, y0 + bar), (x1 - 2*SS, y0 + bar)], fill=(*C["surf1"], 200), width=SS)
    for i, col in enumerate(["red", "yellow", "green"]):
        cx = x0 + (30 + i * 28) * SS; cy = y0 + bar / 2
        d.ellipse([cx - 8*SS, cy - 8*SS, cx + 8*SS, cy + 8*SS], fill=(*C[col], 230))
    ft = ImageFont.truetype(F % "Regular", 18 * SS)
    tw = d.textlength(title, font=ft)
    d.text(((x0 + x1) / 2 - tw / 2, y0 + bar / 2 - 12 * SS), title, font=ft, fill=(*C["sub0"], 230))
    # code
    f = ImageFont.truetype(F % "Regular", 24 * SS); fi = ImageFont.truetype(F % "Italic", 24 * SS)
    lh = 40 * SS; y = y0 + bar + 26 * SS
    for n, line in enumerate(LOGIN_CS, 1):
        d.text((x0 + 26*SS, y), f"{n:>2}", font=f, fill=(*C["surf2"], 255))
        x = x0 + 86 * SS
        if line.strip().startswith("//"):
            d.text((x, y), line, font=fi, fill=(*C["ov1"], 255))
        else:
            for t, col in tokens(line):
                if col: d.text((x, y), t, font=f, fill=(*C[col], 255))
                x += d.textlength(t, font=f)
        y += lh
    # blinking-cursor block on the last line
    d.rectangle([x0 + 86*SS, y + 4*SS, x0 + 100*SS, y + 30*SS], fill=(*C["blue"], 255))

def primary(logo, rng):
    w, h = MON_W * SS, MON_H * SS; cx, cy = w / 2, h * 0.5
    img = glyph_backdrop(w, h, rng)
    glyph_field(img, rng, cx, cy, avoid_scale=1.0, density=1.1)
    # darken the middle so the login dialog reads cleanly
    D = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(D).ellipse([cx - w*0.17, cy - h*0.55, cx + w*0.17, cy + h*0.55], fill=(*C["crust"], 200))
    img.alpha_composite(D.filter(ImageFilter.GaussianBlur(90 * SS)))
    # left: the KWK mark
    lx = w * 0.185; pw, ph = w * 0.25, h * 0.60
    frosted_card(img, (lx - pw/2, h*0.5 - ph/2, lx + pw/2, h*0.5 + ph/2), radius=28, tint_alpha=150, border_alpha=120)
    place_logo(img, logo, lx, h * 0.45, h * 0.40, glow=0.75)
    tagline(img, lx, h * 0.69, size=22, rule=50, backing=False)
    # right: an editor window "running" the login
    ww, wh = w * 0.285, h * 0.60; rx = w * 0.815
    code_window(img, (rx - ww/2, h*0.5 - wh/2, rx + ww/2, h*0.5 + wh/2))
    return finish(img, MON_W, MON_H, rng)

def secondary(logo, rng):
    return finish(glyphs_canvas(MON_W, MON_H, logo, rng), MON_W, MON_H, rng)

def avatar(logo):
    S = 512 * SS; img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    bg = to_img(vgrad(S, S, [(0, C["surf0"]), (1, C["crust"])]))
    glow_blob(bg, S/2, S*0.45, S*0.45, C["blue"], 90)
    m = Image.new("L", (S, S), 0); ImageDraw.Draw(m).ellipse([0, 0, S-1, S-1], fill=255)
    bg.putalpha(m); img.alpha_composite(bg)
    place_logo(img, logo, S/2, S/2, S*0.74, glow=0.6, blur=8)
    return img.resize((512, 512), Image.LANCZOS)

def wordmark(logo):
    Hh = 96; S = SS
    f = ImageFont.truetype(F % "Light", 34 * S)
    t = "K O D E   W I T H   K E V I N"
    tw = ImageDraw.Draw(Image.new("RGBA", (1, 1))).textlength(t, font=f)
    lg = logo.resize((round(logo.width * Hh*S / logo.height), Hh*S), Image.LANCZOS)
    W = int(lg.width + 28*S + tw); img = Image.new("RGBA", (W, Hh*S), (0, 0, 0, 0))
    img.alpha_composite(lg, (0, 0))
    ImageDraw.Draw(img).text((lg.width + 28*S, Hh*S/2 - 22*S), t, font=f, fill=(*C["text"], 235))
    return img.resize((W // S, Hh), Image.LANCZOS)

if __name__ == "__main__":
    src, out = sys.argv[1], sys.argv[2]; os.makedirs(out, exist_ok=True)
    logo = load_logo(src)
    stage = Image.new("RGB", (MON_W * 2, MON_H))
    stage.paste(primary(logo, random.Random(2026)), (0, 0))
    stage.paste(secondary(logo, random.Random(sum(map(ord, "glyphs")) + 11)), (MON_W, 0))
    stage.save(f"{out}/kwk-login.png", optimize=True)
    avatar(logo).save(f"{out}/kwk-avatar.png")
    wordmark(logo).save(f"{out}/kwk-wordmark.png")
    print("\n".join(f"{out}/{n}" for n in ("kwk-login.png", "kwk-avatar.png", "kwk-wordmark.png")))
