#!/usr/bin/env python3
"""Genera el icono maestro de «Corazón de Luz» (1024×1024).

Un corazón-sol de Tuluá —rojo, con chispa dorada— sobre un fondo verde de
bandera, escoltado por hojas de café y un destello de río. El resultado se usa
con flutter_launcher_icons para Android, iOS, web, Windows y macOS.

Requiere Pillow y numpy. Uso: python tool/generate_icon.py
"""
from __future__ import annotations

import math
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "icon" / "app_icon.png"
S = 2048  # se reduce a 1024 con LANCZOS para un antialiasing impecable
CENTER = S / 2


def cubic(p0, c1, c2, p3, steps=40):
    pts = []
    for i in range(steps):
        t = i / steps
        u = 1 - t
        pts.append(
            (
                u**3 * p0[0] + 3 * u * u * t * c1[0] + 3 * u * t * t * c2[0] + t**3 * p3[0],
                u**3 * p0[1] + 3 * u * u * t * c1[1] + 3 * u * t * t * c2[1] + t**3 * p3[1],
            )
        )
    return pts


def heart_points(center, width):
    cx, cy = center
    w = width
    h = w * 0.94
    left = cx - w / 2
    top = cy - h / 2
    pts = []
    pts += cubic((cx, top + h * 0.3), (cx - w * 0.1, top + h * 0.06), (left + w * 0.06, top + h * 0.12), (left + w * 0.02, top + h * 0.36))
    pts += cubic((left + w * 0.02, top + h * 0.36), (left, top + h * 0.58), (left + w * 0.24, top + h * 0.76), (cx, top + h))
    pts += cubic((cx, top + h), (left + w * 0.76, top + h * 0.76), (left + w, top + h * 0.58), (left + w * 0.98, top + h * 0.36))
    pts += cubic((left + w * 0.98, top + h * 0.36), (left + w * 0.94, top + h * 0.12), (cx + w * 0.1, top + h * 0.06), (cx, top + h * 0.3))
    return pts


def spark_points(center, outer, inner_factor=0.22):
    cx, cy = center
    inner = outer * inner_factor
    points = []
    for i in range(8):
        r = outer if i % 2 == 0 else inner
        angle = -math.pi / 2 + i * math.pi / 4
        points.append((cx + math.cos(angle) * r, cy + math.sin(angle) * r))
    return points


def leaf_points(base, tip, width):
    bx, by = base
    tx, ty = tip
    dx, dy = tx - bx, ty - by
    length = math.hypot(dx, dy)
    nx, ny = -dy / length, dx / length
    mx, my = bx + dx * 0.48, by + dy * 0.48
    c1 = (mx + nx * width, my + ny * width)
    c2 = (mx - nx * width, my - ny * width)
    pts = []
    for i in range(25):
        t = i / 24
        u = 1 - t
        pts.append((u * u * bx + 2 * u * t * c1[0] + t * t * tx, u * u * by + 2 * u * t * c1[1] + t * t * ty))
    for i in range(25):
        t = i / 24
        u = 1 - t
        pts.append((u * u * tx + 2 * u * t * c2[0] + t * t * bx, u * u * ty + 2 * u * t * c2[1] + t * t * by))
    return pts


def screen(base: np.ndarray, layer: np.ndarray) -> np.ndarray:
    return 1.0 - (1.0 - base) * (1.0 - np.clip(layer, 0, 1))


def main() -> None:
    y, x = np.mgrid[0:S, 0:S].astype(np.float32) / (S - 1)
    t = np.clip((x + y) / 2, 0, 1)[..., None]
    c0 = np.array([31, 98, 77], dtype=np.float32) / 255
    c1 = np.array([8, 38, 30], dtype=np.float32) / 255
    canvas = c0 * (1 - t) + c1 * t

    def add_glow(cx, cy, radius, color, intensity):
        nonlocal canvas
        dist = np.sqrt((x - cx) ** 2 + (y - cy) ** 2) / radius
        falloff = (np.clip(1 - dist, 0, 1) ** 2.2) * intensity
        glow = np.array(color, dtype=np.float32)[None, None, :] / 255 * falloff[..., None]
        canvas = screen(canvas, glow)

    add_glow(0.5, 0.42, 0.62, [245, 196, 104], 0.42)
    add_glow(0.14, 0.86, 0.52, [42, 147, 163], 0.3)
    add_glow(0.88, 0.16, 0.5, [232, 131, 74], 0.18)

    base = Image.fromarray((canvas * 255).astype(np.uint8), "RGB").convert("RGBA")

    # Tejido tenue de guadua y estrellas de papel.
    weave = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    wd = ImageDraw.Draw(weave)
    for offset in range(-S, S * 2, 150):
        wd.line([(offset, 0), (offset + S, S)], fill=(255, 244, 223, 10), width=5)
        wd.line([(offset + S, 0), (offset, S)], fill=(255, 244, 223, 9), width=5)
    rng = random.Random(2727)
    for _ in range(90):
        px, py = rng.uniform(0, S), rng.uniform(0, S)
        rr = rng.uniform(1.8, 5.5)
        alpha = int(35 + rng.random() * 100)
        wd.ellipse((px - rr, py - rr, px + rr, py + rr), fill=(255, 246, 225, alpha))
    base.alpha_composite(weave)

    # Rayos de sol de feria.
    rays = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    rd = ImageDraw.Draw(rays)
    for i in range(20):
        angle = i * 2 * math.pi / 20
        long = i % 2 == 0
        r0 = 600 if long else 640
        r1 = 790 if long else 730
        rd.line(
            [(CENTER + math.cos(angle) * r0, CENTER - 70 + math.sin(angle) * r0),
             (CENTER + math.cos(angle) * r1, CENTER - 70 + math.sin(angle) * r1)],
            fill=(247, 207, 133, 115 if long else 80),
            width=42,
        )
        for rr in (0, 1):
            px = CENTER + math.cos(angle) * (r1 if rr else r0)
            py = CENTER - 70 + math.sin(angle) * (r1 if rr else r0)
            rd.ellipse((px - 21, py - 21, px + 21, py + 21), fill=(247, 207, 133, 115 if long else 80))
    base.alpha_composite(rays.filter(ImageFilter.GaussianBlur(3)))

    # Halo cálido tras el corazón.
    halo = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    for i in range(24):
        rr = 860 - i * 26
        hd.ellipse((CENTER - rr, CENTER - 70 - rr, CENTER + rr, CENTER - 70 + rr), fill=(249, 208, 138, 4))
    base.alpha_composite(halo)

    # Hojas de café y cacao.
    def draw_leaf(base_pt, tip_pt, width, colors, alpha=255):
        layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        path = leaf_points(base_pt, tip_pt, width)
        ImageDraw.Draw(layer).polygon(path, fill=colors[0] + (alpha,))
        # Degradado a lo largo de la hoja.
        grad = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        gd = ImageDraw.Draw(grad)
        gd.polygon(path, fill=colors[1] + (alpha,))
        mask = Image.new("L", (S, S), 0)
        ImageDraw.Draw(mask).polygon(path, fill=255)
        # Recorta el degradado con una máscara vertical suave.
        ys, xs = np.mgrid[0:S, 0:S].astype(np.float32)
        f = np.clip((ys - min(base_pt[1], tip_pt[1])) / max(1, abs(tip_pt[1] - base_pt[1])), 0, 1)
        grad.putalpha(Image.fromarray((f * alpha).astype(np.uint8), "L"))
        layer = Image.alpha_composite(layer, Image.composite(grad, Image.new("RGBA", (S, S), (0, 0, 0, 0)), mask))
        # Nervio central.
        ImageDraw.Draw(layer).line([base_pt, tip_pt], fill=(255, 247, 225, 70), width=10)
        return layer

    leaf_a = draw_leaf((900, 1580), (390, 1180), 185, ((185, 220, 165), (70, 150, 112)))
    leaf_b = draw_leaf((1148, 1580), (1658, 1180), 185, ((185, 220, 165), (70, 150, 112)))
    leaf_c = draw_leaf((1010, 1690), (560, 1780), 130, ((126, 194, 138), (46, 116, 84)))
    leaf_d = draw_leaf((1038, 1690), (1488, 1780), 130, ((126, 194, 138), (46, 116, 84)))
    for leaf in (leaf_a, leaf_b, leaf_c, leaf_d):
        base.alpha_composite(leaf)

    # Arroyo turquesa bajo el corazón.
    river = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    rdraw = ImageDraw.Draw(river)
    rdraw.arc((600, 1380, 1500, 1900), 200, 342, fill=(126, 208, 208, 210), width=64)
    rdraw.arc((640, 1360, 1460, 1840), 205, 338, fill=(226, 248, 242, 130), width=18)
    base.alpha_composite(river.filter(ImageFilter.GaussianBlur(2)))

    # Corazón.
    heart = heart_points((CENTER, CENTER - 70), 690)
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).polygon(heart, fill=255)

    # Sombra/brillo.
    glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(glow).polygon(heart, fill=(232, 120, 72, 255))
    base.alpha_composite(glow.filter(ImageFilter.GaussianBlur(95)))
    base.alpha_composite(glow.filter(ImageFilter.GaussianBlur(45)))

    ys, xs = np.mgrid[0:S, 0:S].astype(np.float32)
    ty = np.clip((ys - (CENTER - 70 - 325)) / 650, 0, 1)[..., None]
    top = np.array([246, 112, 84], dtype=np.float32)
    mid = np.array([200, 64, 58], dtype=np.float32)
    bottom = np.array([135, 35, 40], dtype=np.float32)
    grad = np.where(ty < 0.5, top + (mid - top) * (ty / 0.5), mid + (bottom - mid) * ((ty - 0.5) / 0.5))
    heart_rgba = np.zeros((S, S, 4), dtype=np.uint8)
    heart_rgba[..., :3] = np.clip(grad, 0, 255).astype(np.uint8)
    heart_rgba[..., 3] = np.array(mask)
    base.alpha_composite(Image.fromarray(heart_rgba, "RGBA"))

    # Brillo superior izquierdo del corazón.
    gloss = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(gloss).ellipse((760, 760, 1000, 930), fill=(255, 236, 214, 95))
    gloss = gloss.filter(ImageFilter.GaussianBlur(45))
    gloss.putalpha(Image.composite(gloss.getchannel("A"), Image.new("L", (S, S), 0), mask))
    base.alpha_composite(gloss)

    # Borde crema del corazón.
    edge = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ed = ImageDraw.Draw(edge)
    ed.line(heart + [heart[0]], fill=(255, 225, 170, 150), width=22, joint="curve")
    base.alpha_composite(edge.filter(ImageFilter.GaussianBlur(2)))

    # Chispa dorada central.
    spark_center = (CENTER, CENTER - 96)
    for outer, color, blur in ((300, (255, 214, 140, 190), 55), (205, (255, 232, 165, 255), 14), (118, (255, 250, 232, 255), 3)):
        layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(layer).polygon(spark_points(spark_center, outer), fill=color)
        layer = layer.filter(ImageFilter.GaussianBlur(blur))
        base.alpha_composite(layer)

    # Cerezas de café junto a las hojas.
    fruit = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    fd = ImageDraw.Draw(fruit)
    for cx, cy in ((650, 1540), (700, 1590), (600, 1605), (1398, 1540), (1348, 1590), (1448, 1605)):
        fd.ellipse((cx - 34, cy - 34, cx + 34, cy + 34), fill=(200, 64, 58, 255))
        fd.ellipse((cx - 16, cy - 20, cx - 2, cy - 6), fill=(255, 190, 160, 150))
    base.alpha_composite(fruit)

    # Destellos secundarios.
    for (cx, cy, outer, color) in ((470, 620, 48, (255, 226, 165, 230)), (1590, 760, 38, (255, 244, 220, 210)), (1480, 460, 26, (126, 208, 208, 220)), (560, 460, 24, (255, 244, 220, 200))):
        layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(layer).polygon(spark_points((cx, cy), outer), fill=color)
        base.alpha_composite(layer.filter(ImageFilter.GaussianBlur(14)))
        base.alpha_composite(layer)

    # Viñeta suave y reducción final.
    vig = np.clip((np.sqrt((x - 0.5) ** 2 + (y - 0.5) ** 2) - 0.4) / 0.44, 0, 1)
    arr = np.array(base.convert("RGB"), dtype=np.float32)
    arr *= 1 - 0.26 * vig[..., None] ** 1.6
    arr = np.clip(arr, 0, 255)
    final = Image.fromarray(arr.astype(np.uint8), "RGB").resize((1024, 1024), Image.LANCZOS)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    final.save(OUT, "PNG", optimize=True)
    favicon = ROOT / "web" / "favicon.png"
    if favicon.parent.exists():
        final.resize((64, 64), Image.LANCZOS).save(favicon, "PNG", optimize=True)
    print("icono escrito:", OUT, final.size)


if __name__ == "__main__":
    main()
