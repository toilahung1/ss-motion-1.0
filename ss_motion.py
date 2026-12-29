#!/usr/bin/env python3
"""
SS-Motion 1.0 — Cross-Platform Fallback Renderer for Windows & Linux (Zero Chrome, Zero Node.js).
Reads the exact same scene.json schema as the 119 KB native macOS binary.
"""
from __future__ import annotations

import json
import math
import pathlib
import sys
import time

import cv2  # type: ignore
import numpy as np  # type: ignore
from PIL import Image, ImageDraw, ImageFont


def _hex(s: str | None, default=(250, 249, 245)) -> tuple[int, int, int]:
    if not s:
        return default
    h = s.strip().lstrip("#")
    if len(h) == 6:
        try:
            return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))
        except Exception:
            pass
    return default


def _ease_out(t: float) -> float:
    u = 1.0 - max(0.0, min(1.0, t))
    return 1.0 - u * u * u


def _spring_out(t: float) -> float:
    x = max(0.0, min(1.0, t))
    if x <= 0.0 or x >= 1.0:
        return x
    return 1.0 - math.exp(-7.5 * x) * math.cos(11.0 * x)


def _font(size: int, bold: bool = True) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    cands = [
        "C:/Windows/Fonts/arialbd.ttf" if bold else "C:/Windows/Fonts/arial.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf" if bold else "/System/Library/Fonts/Supplemental/Arial.ttf",
    ]
    for p in cands:
        if pathlib.Path(p).exists():
            try:
                return ImageFont.truetype(p, max(10, int(size)))
            except Exception:
                pass
    return ImageFont.load_default()


def render_project(scene_path: pathlib.Path, out_path: pathlib.Path) -> dict:
    proj = json.loads(scene_path.read_text(encoding="utf-8"))
    W, H, fps = int(proj["width"]), int(proj["height"]), max(1, int(proj["fps"]))
    scenes = proj["scenes"]
    total_dur = sum(float(s["duration"]) for s in scenes)
    total_frames = max(1, int(round(total_dur * fps)))
    base_dir = scene_path.parent
    img_cache: dict[str, Image.Image] = {}

    out_path.parent.mkdir(parents=True, exist_ok=True)
    writer = cv2.VideoWriter(str(out_path), cv2.VideoWriter_fourcc(*"avc1"), float(fps), (W, H))
    if not writer.isOpened():
        writer = cv2.VideoWriter(str(out_path), cv2.VideoWriter_fourcc(*"mp4v"), float(fps), (W, H))

    t0 = time.time()
    first_ms = 0.0
    for f_idx in range(total_frames):
        gt = f_idx / float(fps)
        acc = 0.0
        active_sc = scenes[-1]
        local_t = 0.0
        for s_idx, sc in enumerate(scenes):
            dur = float(sc["duration"])
            if gt < acc + dur or s_idx == len(scenes) - 1:
                active_sc = sc
                local_t = gt - acc
                break
            acc += dur

        canvas = Image.new("RGB", (W, H), _hex(active_sc.get("background") or proj.get("background")))
        draw = ImageDraw.Draw(canvas)

        for el in active_sc.get("elements", []):
            delay = float(el.get("delay") or 0.0)
            dur = max(0.05, float(el.get("duration") or 0.55))
            raw_t = (local_t - delay) / dur
            if raw_t < 0.0:
                continue
            anim = el.get("anim") or "fade"
            dy = 0.0
            if anim == "slide_up":
                dy = (1.0 - _ease_out(raw_t)) * 42.0
            elif anim == "spring_up":
                dy = (1.0 - _spring_out(raw_t)) * 56.0

            cx = int(float(el.get("x", 0.5)) * W)
            cy = int(float(el.get("y", 0.5)) * H + dy)
            et = el.get("type", "")

            if et in ("card", "rect"):
                rw, rh = int(float(el.get("w", 0.84)) * W), int(float(el.get("h", 0.22)) * H)
                rad = int(float(el.get("radius", 24)))
                box = [cx - rw // 2, cy - rh // 2, cx + rw // 2, cy + rh // 2]
                draw.rounded_rectangle(box, radius=rad, fill=_hex(el.get("bg"), (255, 255, 255)), outline=_hex(el.get("border"), (229, 224, 213)), width=2)
            elif et == "pill":
                txt = str(el.get("text") or "")
                fsz = int(float(el.get("size", 28)))
                f = _font(fsz, True)
                bb = draw.textbbox((0, 0), txt, font=f)
                pw, ph = (bb[2] - bb[0]) + 64, int(fsz * 2.0)
                box = [cx - pw // 2, cy - ph // 2, cx + pw // 2, cy + ph // 2]
                draw.rounded_rectangle(box, radius=ph // 2, fill=_hex(el.get("bg"), (253, 243, 238)), outline=_hex(el.get("border"), (230, 184, 162)), width=2)
                draw.text((cx - (bb[2] - bb[0]) // 2, cy - (bb[3] - bb[1]) // 2 - 2), txt, fill=_hex(el.get("color"), (181, 84, 50)), font=f)
            elif et in ("text", "counter"):
                if et == "counter":
                    fv, tv = float(el.get("from", 0)), float(el.get("to", 100))
                    val = fv + (tv - fv) * _ease_out(raw_t)
                    num = str(int(round(val))) if abs(tv - round(tv)) < 0.01 else f"{val:.1f}"
                    txt = f"{el.get('prefix', '')}{num}{el.get('suffix', '')}"
                else:
                    txt = str(el.get("text") or "")
                fsz = int(float(el.get("size", 54)))
                f = _font(fsz, (el.get("weight") or "bold").lower() == "bold")
                lines = txt.split("\n")
                lh = int(fsz * 1.28)
                sy = cy - (len(lines) * lh) // 2
                for idx, ln in enumerate(lines):
                    bb = draw.textbbox((0, 0), ln, font=f)
                    draw.text((cx - (bb[2] - bb[0]) // 2, sy + idx * lh), ln, fill=_hex(el.get("color"), (31, 30, 27)), font=f)
            elif et == "progress_bar":
                bw, bh = int(float(el.get("w", 0.72)) * W), int(float(el.get("h", 14)))
                box = [cx - bw // 2, cy - bh // 2, cx + bw // 2, cy + bh // 2]
                draw.rounded_rectangle(box, radius=bh // 2, fill=_hex(el.get("bg"), (229, 224, 213)))
                p = _ease_out((local_t - delay) / max(0.1, float(active_sc["duration"]) - delay - 0.15))
                fw = max(bh, int(bw * p))
                draw.rounded_rectangle([box[0], box[1], box[0] + fw, box[3]], radius=bh // 2, fill=_hex(el.get("fill"), (201, 100, 66)))
            elif et == "image" and el.get("src"):
                src_s = str(el["src"])
                if src_s not in img_cache:
                    p = pathlib.Path(src_s) if pathlib.Path(src_s).is_absolute() else (base_dir / src_s)
                    if p.exists():
                        img_cache[src_s] = Image.open(p).convert("RGB")
                if src_s in img_cache:
                    rw, rh = int(float(el.get("w", 0.84)) * W), int(float(el.get("h", 0.36)) * H)
                    im = img_cache[src_s].resize((rw, rh), Image.Resampling.LANCZOS)
                    canvas.paste(im, (cx - rw // 2, cy - rh // 2))

        bgr = cv2.cvtColor(np.asarray(canvas, dtype=np.uint8), cv2.COLOR_RGB2BGR)
        writer.write(bgr)
        if f_idx == 0:
            first_ms = (time.time() - t0) * 1000.0

    writer.release()
    elapsed = time.time() - t0
    return {
        "ok": True,
        "engine": "SS-Motion 1.0 (Portable Python/Pillow/OpenCV)",
        "resolution": f"{W}x{H}",
        "fps": fps,
        "frames": total_frames,
        "render_sec": round(elapsed, 2),
        "effective_fps": round(total_frames / max(0.001, elapsed), 1),
        "first_frame_ms": round(first_ms, 1),
        "output": str(out_path),
    }


if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python ss_motion.py <scene.json> <output.mp4>")
        sys.exit(1)
    print(json.dumps(render_project(pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])), ensure_ascii=False))
