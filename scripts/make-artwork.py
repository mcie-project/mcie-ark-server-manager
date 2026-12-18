#!/usr/bin/env python3
"""Génère l'habillage graphique original de MCIE ARK Server Manager.
Illustration vectorielle originale (paysage préhistorique) — aucune image du jeu n'est utilisée.
Dépendance : pip install cairocffi
"""
import math
import random
import sys
from pathlib import Path

import cairocffi as cairo

OUT = Path(sys.argv[1] if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "artwork")
OUT.mkdir(parents=True, exist_ok=True)


def lerp(a, b, t):
    return a + (b - a) * t


def hexrgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def ridge(ctx, W, H, base, amp, seed, rough=6, step=None):
    """Ligne de crête aléatoire (somme de sinus) fermée vers le bas."""
    rnd = random.Random(seed)
    waves = [(rnd.uniform(0.5, 3.5) * (i + 1), rnd.uniform(0, 6.28), amp / (i + 1.3)) for i in range(rough)]
    step = step or max(2, W // 300)
    ctx.move_to(0, H)
    for x in range(0, W + step, step):
        y = base + sum(a * math.sin(f * x / W * math.pi * 2 + p) for f, p, a in waves)
        ctx.line_to(x, y)
    ctx.line_to(W, H)
    ctx.close_path()


def palm(ctx, x, y, h, lean, s):
    """Palmier en silhouette."""
    tx, ty = x + lean * h, y - h
    ctx.set_line_width(h * 0.045)
    ctx.move_to(x, y)
    ctx.curve_to(x + lean * h * 0.2, y - h * 0.4, tx - lean * h * 0.3, ty + h * 0.25, tx, ty)
    ctx.stroke()
    for i in range(7):
        a = -math.pi / 2 + (i - 3) * 0.5 + lean * 0.3
        L = h * (0.42 + 0.08 * (i % 2))
        ex, ey = tx + math.cos(a) * L, ty + math.sin(a) * L * 0.6 + L * 0.45
        mx, my = tx + math.cos(a) * L * 0.5, ty + math.sin(a) * L * 0.5 - L * 0.12
        ctx.move_to(tx, ty)
        ctx.curve_to(mx, my - L * 0.05, mx, my, ex, ey)
        ctx.curve_to(mx, my + L * 0.12, mx, my + L * 0.06, tx, ty)
        ctx.fill()


def sauropod(ctx, x, y, s, flip=1):
    """Dinosaure à long cou (silhouette originale)."""
    def P(px, py):
        return x + px * s * flip, y + py * s

    ctx.move_to(*P(-1.9, -0.55))                       # bout de la queue
    ctx.curve_to(*P(-1.2, -0.62), *P(-0.75, -0.95), *P(-0.2, -1.05))   # dos
    ctx.curve_to(*P(0.35, -1.12), *P(0.62, -1.05), *P(0.78, -1.2))     # base du cou
    ctx.curve_to(*P(1.0, -1.5), *P(1.15, -2.2), *P(1.32, -2.45))       # cou
    ctx.curve_to(*P(1.4, -2.56), *P(1.62, -2.56), *P(1.7, -2.45))      # tête
    ctx.curve_to(*P(1.66, -2.38), *P(1.48, -2.38), *P(1.42, -2.3))
    ctx.curve_to(*P(1.3, -2.0), *P(1.2, -1.4), *P(0.98, -0.95))        # gorge
    ctx.line_to(*P(0.9, -0.62))
    ctx.line_to(*P(0.88, 0.0)); ctx.line_to(*P(0.68, 0.0)); ctx.line_to(*P(0.66, -0.5))   # patte avant
    ctx.line_to(*P(0.45, -0.48))
    ctx.line_to(*P(0.44, 0.0)); ctx.line_to(*P(0.26, 0.0)); ctx.line_to(*P(0.24, -0.5))
    ctx.curve_to(*P(-0.1, -0.46), *P(-0.3, -0.5), *P(-0.45, -0.52))
    ctx.line_to(*P(-0.42, 0.0)); ctx.line_to(*P(-0.62, 0.0)); ctx.line_to(*P(-0.66, -0.52))  # patte arrière
    ctx.line_to(*P(-0.8, -0.55))
    ctx.line_to(*P(-0.78, 0.0)); ctx.line_to(*P(-0.98, 0.0)); ctx.line_to(*P(-1.0, -0.6))
    ctx.curve_to(*P(-1.3, -0.52), *P(-1.6, -0.5), *P(-1.9, -0.55))
    ctx.close_path()
    ctx.fill()


def theropod(ctx, x, y, s, flip=1):
    """Grand prédateur bipède (silhouette originale)."""
    def P(px, py):
        return x + px * s * flip, y + py * s

    ctx.move_to(*P(-1.6, -1.05))
    ctx.curve_to(*P(-1.0, -1.25), *P(-0.4, -1.45), *P(0.25, -1.5))    # dos
    ctx.curve_to(*P(0.5, -1.55), *P(0.62, -1.7), *P(0.72, -1.78))     # nuque
    ctx.line_to(*P(1.18, -1.8)); ctx.line_to(*P(1.22, -1.66))          # crâne / museau
    ctx.line_to(*P(0.98, -1.6)); ctx.line_to(*P(1.12, -1.52)); ctx.line_to(*P(0.78, -1.48))  # mâchoire
    ctx.curve_to(*P(0.7, -1.38), *P(0.6, -1.28), *P(0.5, -1.18))
    ctx.line_to(*P(0.62, -1.05)); ctx.line_to(*P(0.58, -1.0)); ctx.line_to(*P(0.44, -1.1))  # petit bras
    ctx.curve_to(*P(0.3, -0.95), *P(0.15, -0.88), *P(0.05, -0.85))
    ctx.line_to(*P(0.14, -0.45)); ctx.line_to(*P(0.05, -0.05)); ctx.line_to(*P(0.22, 0.0))   # jambe avant
    ctx.line_to(*P(-0.05, 0.0)); ctx.line_to(*P(-0.08, -0.45)); ctx.line_to(*P(-0.2, -0.8))
    ctx.line_to(*P(-0.3, -0.45)); ctx.line_to(*P(-0.38, -0.05)); ctx.line_to(*P(-0.22, 0.0))  # jambe arrière
    ctx.line_to(*P(-0.5, 0.0)); ctx.line_to(*P(-0.52, -0.5)); ctx.line_to(*P(-0.55, -0.85))
    ctx.curve_to(*P(-0.9, -0.95), *P(-1.3, -1.0), *P(-1.6, -1.05))
    ctx.close_path()
    ctx.fill()


def ptero(ctx, x, y, s):
    """Reptile volant (silhouette)."""
    ctx.move_to(x - s, y - s * 0.15)
    ctx.curve_to(x - s * 0.5, y - s * 0.35, x - s * 0.2, y - s * 0.05, x, y)
    ctx.curve_to(x + s * 0.2, y - s * 0.05, x + s * 0.5, y - s * 0.35, x + s, y - s * 0.15)
    ctx.curve_to(x + s * 0.5, y - s * 0.1, x + s * 0.2, y + s * 0.12, x + s * 0.05, y + s * 0.1)
    ctx.line_to(x + s * 0.35, y + s * 0.02)
    ctx.line_to(x, y + s * 0.15)
    ctx.curve_to(x - s * 0.2, y + s * 0.12, x - s * 0.5, y - s * 0.1, x - s, y - s * 0.15)
    ctx.fill()


def scene(W, H, seed=7, title=True, darken=0.0, horizon=0.63):
    surf = cairo.ImageSurface(cairo.FORMAT_RGB24, W, H)
    ctx = cairo.Context(surf)
    hy = H * horizon

    # ciel
    g = cairo.LinearGradient(0, 0, 0, hy)
    for t, c in ((0, "#140c2e"), (0.35, "#3b1b4f"), (0.62, "#a63d40"), (0.85, "#ee7a2f"), (1, "#ffc15e")):
        g.add_color_stop_rgb(t, *hexrgb(c))
    ctx.set_source(g); ctx.paint()

    # étoiles
    rnd = random.Random(seed)
    for _ in range(int(W * H / 9000)):
        sx, sy = rnd.uniform(0, W), rnd.uniform(0, hy * 0.45)
        ctx.set_source_rgba(1, 1, 1, rnd.uniform(0.15, 0.7) * (1 - sy / (hy * 0.45)))
        ctx.arc(sx, sy, rnd.uniform(0.4, 1.3) * W / 1920, 0, 6.283); ctx.fill()

    # soleil + halo
    sx, sy, sr = W * 0.62, hy * 0.86, H * 0.11
    halo = cairo.RadialGradient(sx, sy, sr * 0.6, sx, sy, sr * 5)
    halo.add_color_stop_rgba(0, 1, 0.82, 0.45, 0.55)
    halo.add_color_stop_rgba(1, 1, 0.5, 0.2, 0)
    ctx.set_source(halo); ctx.paint()
    sun = cairo.RadialGradient(sx, sy - sr * 0.3, 0, sx, sy, sr)
    sun.add_color_stop_rgb(0, 1, 0.97, 0.85); sun.add_color_stop_rgb(1, 1, 0.78, 0.4)
    ctx.set_source(sun); ctx.arc(sx, sy, sr, 0, 6.283); ctx.fill()

    # volcan + panache
    vx = W * 0.24
    ctx.set_source_rgba(*hexrgb("#4a2140"), 1)
    ctx.move_to(vx - W * 0.28, hy + 4)
    ctx.curve_to(vx - W * 0.12, hy - H * 0.12, vx - W * 0.05, hy - H * 0.3, vx - W * 0.03, hy - H * 0.33)
    ctx.line_to(vx + W * 0.03, hy - H * 0.335)
    ctx.curve_to(vx + W * 0.06, hy - H * 0.28, vx + W * 0.14, hy - H * 0.1, vx + W * 0.3, hy + 4)
    ctx.close_path(); ctx.fill()
    lava = cairo.LinearGradient(0, hy - H * 0.34, 0, hy - H * 0.2)
    lava.add_color_stop_rgba(0, 1, 0.45, 0.1, 0.9); lava.add_color_stop_rgba(1, 1, 0.3, 0.1, 0)
    ctx.set_source(lava)
    ctx.move_to(vx - W * 0.012, hy - H * 0.333); ctx.line_to(vx + W * 0.006, hy - H * 0.335)
    ctx.curve_to(vx + W * 0.01, hy - H * 0.28, vx - W * 0.004, hy - H * 0.24, vx - W * 0.015, hy - H * 0.2)
    ctx.curve_to(vx - W * 0.02, hy - H * 0.25, vx - W * 0.012, hy - H * 0.3, vx - W * 0.012, hy - H * 0.333)
    ctx.fill()
    for i in range(16):
        t = i / 15
        px = vx + math.sin(t * 3) * W * 0.03 + t * W * 0.09
        py = hy - H * 0.35 - t * H * 0.3
        r = H * (0.03 + t * 0.07)
        ctx.set_source_rgba(0.28, 0.16, 0.25, 0.30 * (1 - t * 0.7))
        ctx.arc(px, py, r, 0, 6.283); ctx.fill()

    # montagnes en couches (perspective atmosphérique)
    layers = [("#6a2c4a", hy - H * 0.08, H * 0.05, 11), ("#4b2142", hy - H * 0.03, H * 0.045, 23),
              ("#30173a", hy + H * 0.01, H * 0.03, 37)]
    for col, base, amp, sd in layers:
        ctx.set_source_rgb(*hexrgb(col)); ridge(ctx, W, H, base, amp, sd); ctx.fill()

    # lac et reflets
    lake_top = hy + H * 0.035
    lg = cairo.LinearGradient(0, lake_top, 0, H)
    lg.add_color_stop_rgb(0, *hexrgb("#d9733a")); lg.add_color_stop_rgb(0.35, *hexrgb("#6b2b45"))
    lg.add_color_stop_rgb(1, *hexrgb("#1b0f26"))
    ctx.set_source(lg); ctx.rectangle(0, lake_top, W, H - lake_top); ctx.fill()
    for i in range(40):
        yy = lake_top + (i / 40) ** 1.6 * (H - lake_top) * 0.6
        ww = W * 0.06 * (1 - i / 50) * rnd.uniform(0.6, 1.4)
        ctx.set_source_rgba(1, 0.85, 0.55, 0.35 * (1 - i / 40))
        ctx.rectangle(sx - ww / 2 + rnd.uniform(-W * 0.01, W * 0.01), yy, ww, max(1, H * 0.0025)); ctx.fill()

    # rive lointaine avec troupeau
    shore = hy + H * 0.075
    ctx.save(); ctx.rectangle(W * 0.55, 0, W * 0.45, shore + H * 0.012); ctx.clip()
    ctx.set_source_rgb(*hexrgb("#1f1128"))
    ridge(ctx, W, H, shore, H * 0.008, 41, rough=4); ctx.fill(); ctx.restore()
    ctx.set_source_rgb(*hexrgb("#1f1128"))
    sauropod(ctx, W * 0.73, shore - H * 0.004, H * 0.055, flip=-1)
    sauropod(ctx, W * 0.80, shore - H * 0.002, H * 0.04, flip=-1)
    sauropod(ctx, W * 0.86, shore, H * 0.03, flip=1)

    # premier plan : jungle
    fg = "#0d0814"
    ctx.set_source_rgb(*hexrgb(fg))
    ridge(ctx, W, H, H * 0.93, H * 0.025, 53, rough=5); ctx.fill()
    for (px, ph, ln) in ((0.04, 0.42, 0.18), (0.11, 0.33, -0.12), (0.93, 0.45, -0.2), (0.985, 0.34, 0.1), (0.18, 0.22, 0.25)):
        palm(ctx, W * px, H * 0.95, H * ph, ln, 1)
    for i in range(70):  # fougères
        fx = rnd.uniform(0, W); fh = rnd.uniform(0.03, 0.08) * H
        for k in range(5):
            a = -math.pi / 2 + (k - 2) * 0.45
            ctx.move_to(fx, H * 0.96)
            ctx.curve_to(fx + math.cos(a) * fh * 0.4, H * 0.93 + math.sin(a) * fh * 0.7,
                         fx + math.cos(a) * fh, H * 0.93 + math.sin(a) * fh * 0.6,
                         fx + math.cos(a) * fh * 1.1, H * 0.95 + math.sin(a) * fh * 0.3)
            ctx.set_line_width(max(1.5, H * 0.004)); ctx.stroke()
    theropod(ctx, W * 0.78, H * 0.975, H * 0.1, flip=-1)

    # reptiles volants
    for (px, py, ps) in ((0.42, 0.18, 0.035), (0.47, 0.23, 0.022), (0.37, 0.25, 0.018), (0.7, 0.12, 0.014)):
        ctx.set_source_rgba(0.07, 0.04, 0.1, 0.9); ptero(ctx, W * px, H * py, H * ps)

    if darken:
        ctx.set_source_rgba(0, 0, 0, darken); ctx.paint()

    # vignette
    vg = cairo.RadialGradient(W / 2, H / 2, min(W, H) * 0.4, W / 2, H / 2, max(W, H) * 0.75)
    vg.add_color_stop_rgba(0, 0, 0, 0, 0); vg.add_color_stop_rgba(1, 0, 0, 0, 0.55)
    ctx.set_source(vg); ctx.paint()

    if title:
        draw_title(ctx, W, H, title)
    return surf


def draw_title(ctx, W, H, mode):
    big = H * (0.085 if mode == "big" else 0.06)
    y = H * (0.2 if mode == "big" else 0.13)
    ctx.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    ctx.set_font_size(big * 0.42)
    t1 = "M C I E"
    ext = ctx.text_extents(t1)
    ctx.set_source_rgba(1, 0.8, 0.45, 0.95)
    ctx.move_to(W / 2 - ext[4] / 2, y - big * 0.95); ctx.show_text(t1)

    ctx.set_font_size(big)
    t2 = "ARK SERVER MANAGER"
    ext = ctx.text_extents(t2)
    x = W / 2 - ext[4] / 2
    ctx.set_source_rgba(0, 0, 0, 0.55); ctx.move_to(x + big * 0.04, y + big * 0.05); ctx.show_text(t2)
    g = cairo.LinearGradient(0, y - big, 0, y)
    g.add_color_stop_rgb(0, 1, 0.95, 0.85); g.add_color_stop_rgb(1, 1, 0.72, 0.35)
    ctx.set_source(g); ctx.move_to(x, y); ctx.show_text(t2)

    ctx.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_NORMAL)
    ctx.set_font_size(big * 0.3)
    t3 = "Serveur dédié ARK: Survival Evolved  ·  Debian 13"
    ext = ctx.text_extents(t3)
    ctx.set_source_rgba(1, 0.92, 0.85, 0.85)
    ctx.move_to(W / 2 - ext[4] / 2, y + big * 0.62); ctx.show_text(t3)


if __name__ == "__main__":
    scene(1920, 1080, title="big").write_to_png(str(OUT / "wallpaper-1920x1080.png"))
    scene(1920, 1080, title=False).write_to_png(str(OUT / "wallpaper-notext-1920x1080.png"))
    # menus de démarrage : image sombre pour la lisibilité du texte du menu
    scene(640, 480, title="small", darken=0.35).write_to_png(str(OUT / "splash-640x480.png"))
    scene(1024, 768, title="small", darken=0.35).write_to_png(str(OUT / "splash-1024x768.png"))
    # bandeau du panneau web
    scene(1600, 420, title=False, horizon=0.72).write_to_png(str(OUT / "banner-1600x420.png"))
    print("Images générées dans", OUT)
