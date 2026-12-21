#!/usr/bin/env python3
"""Genera el icono maestro de Lumen (1024×1024) sin dependencias externas de arte.

Dibuja el cielo nocturno, la chispa dorada de cuatro puntas y su órbita de luz.
Requiere Pillow y numpy (incluidos en el entorno de desarrollo del proyecto).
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


def screen(base: np.ndarray, glow: np.ndarray) -> np.ndarray:
    return 1.0 - (1.0 - base) * (1.0 - np.clip(glow, 0, 1))


def main() -> None:
    # 1. Fondo: gradiente diagonal profundo con nebulosas de color.
    y, x = np.mgrid[0:S, 0:S].astype(np.float32) / (S - 1)
    t = np.clip((x + y) / 2, 0, 1)[..., None]
    c0 = np.array([15, 26, 64], dtype=np.float32) / 255
    c1 = np.array([5, 8, 23], dtype=np.float32) / 255
    canvas = c0 * (1 - t) + c1 * t

    def add_glow(cx: float, cy: float, radius: float, color, intensity: float):
        nonlocal canvas
        dist = np.sqrt((x - cx) ** 2 + (y - cy) ** 2) / radius
        falloff = (np.clip(1 - dist, 0, 1) ** 2.2) * intensity
        glow = np.array(color, dtype=np.float32)[None, None, :] / 255 * falloff[..., None]
        canvas = screen(canvas, glow)

    add_glow(0.18, 0.16, 0.72, [111, 231, 245], 0.5)
    add_glow(0.82, 0.84, 0.78, [164, 147, 255], 0.52)
    add_glow(0.55, 0.45, 0.48, [255, 200, 120], 0.22)
    add_glow(0.16, 0.88, 0.48, [255, 158, 196], 0.22)

    base = Image.fromarray((canvas * 255).astype(np.uint8), "RGB").convert("RGBA")

    # 2. Polvo de estrellas.
    rng = random.Random(2026)
    stars = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    draw = ImageDraw.Draw(stars)
    for i in range(150):
        px = rng.uniform(0, S)
        py = rng.uniform(0, S)
        if (px - CENTER) ** 2 + (py - CENTER) ** 2 < 560**2:
            continue
        radius = 1.2 + rng.random() ** 2.4 * 3.8
        alpha = int(35 + rng.random() * 150)
        color = (255, 255, 255, alpha)
        if i % 9 == 0:
            color = (111, 231, 245, alpha)
        elif i % 13 == 0:
            color = (255, 210, 138, alpha)
        draw.ellipse((px - radius, py - radius, px + radius, py + radius), fill=color)
    base.alpha_composite(stars)

    # 3. Halos grandes detrás del emblema.
    def radial_layer(radius: int, stops: list[tuple[float, tuple[int, int, int], int]]) -> Image.Image:
        size = radius * 2
        ys, xs = np.mgrid[0:size, 0:size].astype(np.float32)
        d = np.sqrt((xs - radius) ** 2 + (ys - radius) ** 2) / radius
        rgba = np.zeros((size, size, 4), dtype=np.float32)
        for i in range(len(stops) - 1):
            a0, col0, al0 = stops[i]
            a1, col1, al1 = stops[i + 1]
            mask = (d >= a0) & (d <= a1)
            f = np.clip((d - a0) / (a1 - a0), 0, 1)
            if a1 == a0:
                f = np.zeros_like(f)
            for ch in range(3):
                rgba[..., ch][mask] = (col0[ch] * (1 - f) + col1[ch] * f)[mask]
            rgba[..., 3][mask] = (al0 * (1 - f) + al1 * f)[mask]
        return Image.fromarray(rgba.astype(np.uint8), "RGBA")

    gold_halo = radial_layer(
        860,
        [
            (0.0, (255, 214, 150), 120),
            (0.35, (255, 196, 120), 55),
            (0.68, (255, 180, 110), 14),
            (1.0, (255, 170, 100), 0),
        ],
    )
    base.alpha_composite(gold_halo, (int(CENTER - 860), int(CENTER - 860)))

    # 4. Órbita: arcos con extremos redondeados, brillo y satélite.
    def arc(drawer: ImageDraw.ImageDraw, start_deg: float, end_deg: float, color):
        box = (CENTER - RING_R, CENTER - RING_R, CENTER + RING_R, CENTER + RING_R)
        drawer.arc(box, start_deg, end_deg, fill=color, width=RING_W)
        for angle in (start_deg, end_deg):
            rad = math.radians(angle)
            cx = CENTER + RING_R * math.cos(rad)
            cy = CENTER + RING_R * math.sin(rad)
            drawer.ellipse(
                (cx - RING_W / 2, cy - RING_W / 2, cx + RING_W / 2, cy + RING_W / 2),
                fill=color,
            )

    RING_R = 680
    RING_W = 38
    ring = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ring_draw = ImageDraw.Draw(ring)
    arc(ring_draw, 164, 316, (111, 231, 245, 255))
    arc(ring_draw, 344, 496, (255, 210, 138, 255))
    # satélite dorado sobre la órbita
    sat_angle = math.radians(334)
    sx = CENTER + RING_R * math.cos(sat_angle)
    sy = CENTER + RING_R * math.sin(sat_angle)
    ring_draw.ellipse((sx - 46, sy - 46, sx + 46, sy + 46), fill=(255, 222, 160, 255))
    ring_draw.ellipse((sx - 20, sy - 20, sx + 20, sy + 20), fill=(255, 250, 235, 255))

    ring_glow = ring.filter(ImageFilter.GaussianBlur(30))
    base.alpha_composite(ring_glow)
    base.alpha_composite(ring_glow)
    base.alpha_composite(ring)

    # 5. Chispa de cuatro puntas.
    def sparkle_polygon(cx: float, cy: float, outer: float, inner: float) -> list[tuple[float, float]]:
        points = []
        for i in range(8):
            radius = outer if i % 2 == 0 else inner
            angle = -math.pi / 2 + i * math.pi / 4
            points.append((cx + math.cos(angle) * radius, cy + math.sin(angle) * radius))
        return points

    main_outer, main_inner = 520, 128
    spark_mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(spark_mask).polygon(
        sparkle_polygon(CENTER, CENTER, main_outer, main_inner), fill=255
    )

    # Halo difuso de la chispa.
    spark_glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(spark_glow).polygon(
        sparkle_polygon(CENTER, CENTER, main_outer, main_inner),
        fill=(255, 211, 138, 255),
    )
    spark_glow = spark_glow.filter(ImageFilter.GaussianBlur(80))
    base.alpha_composite(spark_glow)
    base.alpha_composite(spark_glow)

    # Relleno con gradiente vertical cálido.
    ys, xs = np.mgrid[0:S, 0:S].astype(np.float32)
    ty = np.clip((ys - (CENTER - main_outer)) / (2 * main_outer), 0, 1)[..., None]
    top = np.array([255, 251, 238], dtype=np.float32)
    mid = np.array([255, 228, 172], dtype=np.float32)
    bottom = np.array([255, 184, 102], dtype=np.float32)
    grad = np.where(ty < 0.55, top + (mid - top) * (ty / 0.55), mid + (bottom - mid) * ((ty - 0.55) / 0.45))
    spark_rgba = np.zeros((S, S, 4), dtype=np.uint8)
    spark_rgba[..., :3] = np.clip(grad, 0, 255).astype(np.uint8)
    spark_rgba[..., 3] = np.array(spark_mask)
    base.alpha_composite(Image.fromarray(spark_rgba, "RGBA"))

    # Brillo interior de la chispa.
    inner_glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(inner_glow).ellipse(
        (CENTER - 150, CENTER - 150, CENTER + 150, CENTER + 150),
        fill=(255, 255, 255, 165),
    )
    inner_glow = inner_glow.filter(ImageFilter.GaussianBlur(95))
    inner_glow.putalpha(Image.composite(inner_glow.getchannel("A"), Image.new("L", (S, S), 0), spark_mask))
    base.alpha_composite(inner_glow)

    # 6. Chispas secundarias.
    def add_sparkle(cx: float, cy: float, outer: float, inner: float, color):
        layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
        ImageDraw.Draw(layer).polygon(sparkle_polygon(cx, cy, outer, inner), fill=color + (255,))
        glow = layer.filter(ImageFilter.GaussianBlur(max(8, outer * 0.55)))
        base.alpha_composite(glow)
        base.alpha_composite(layer)

    add_sparkle(1552, 356, 58, 15, (111, 231, 245))
    add_sparkle(420, 1546, 68, 17, (255, 210, 138))
    add_sparkle(1586, 1514, 42, 11, (180, 168, 255))
    add_sparkle(470, 520, 34, 9, (255, 255, 255))

    # 7. Viñeta y reducción final.
    vig = np.clip((np.sqrt((x - 0.5) ** 2 + (y - 0.5) ** 2) - 0.36) / 0.46, 0, 1)
    arr = np.array(base.convert("RGB"), dtype=np.float32)
    arr *= (1 - 0.34 * vig[..., None] ** 1.6)
    final = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB").resize(
        (1024, 1024), Image.LANCZOS
    )
    OUT.parent.mkdir(parents=True, exist_ok=True)
    final.save(OUT, "PNG", optimize=True)
    favicon = ROOT / "web" / "favicon.png"
    if favicon.parent.exists():
        final.resize((64, 64), Image.LANCZOS).save(favicon, "PNG", optimize=True)
    print("icono escrito:", OUT, final.size)


if __name__ == "__main__":
    main()
