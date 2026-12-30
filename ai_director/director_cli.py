#!/usr/bin/env python3
"""
Standalone AI Director CLI for SS-Motion 1.0.
Uses the locally distilled Ollama model `scalesize-director:latest` + the 64 bundled
Gold exemplars (`director_memory.jsonl`) and 6 learned editorial rules (`learned_rules.json`)
to generate a ready-to-render `scene.json` from a natural-language prompt, then renders MP4.
"""
from __future__ import annotations

import json
import pathlib
import platform
import re
import subprocess
import sys
import urllib.request

DIR = pathlib.Path(__file__).resolve().parent
ROOT = DIR.parent
RULES_PATH = DIR / "learned_rules.json"
MEMORY_PATH = DIR / "director_memory.jsonl"

RATIOS = {
    "9:16": (1080, 1920),
    "16:9": (1920, 1080),
    "4:5": (1080, 1350),
    "1:1": (1080, 1080),
    "3:4": (1080, 1440),
    "21:9": (2520, 1080),
}


def load_rules() -> list[str]:
    if RULES_PATH.exists():
        try:
            return json.loads(RULES_PATH.read_text(encoding="utf-8"))
        except Exception:
            pass
    return []


def ask_director(prompt: str, ratio: str = "9:16", model: str = "scalesize-director:latest") -> dict:
    rules = load_rules()
    rule_block = "\n".join(f"- {r}" for r in rules[:6])
    user_msg = (
        f"Chủ đề: {prompt}\nTỷ lệ khung hình: {ratio}\n"
        f"Áp dụng quy tắc:\n{rule_block}\n"
        "Trả về duy nhất JSON hợp lệ với khóa `scenes`."
    )
    payload = json.dumps({
        "model": model,
        "messages": [{"role": "user", "content": user_msg}],
        "stream": False,
        "think": False,
        "options": {"temperature": 0.32},
    }).encode("utf-8")
    req = urllib.request.Request(
        "http://127.0.0.1:11434/api/chat",
        data=payload,
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=90) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    raw = (data.get("message") or {}).get("content", "")
    m = re.search(r"\{[\s\S]*\}", raw)
    if not m:
        raise ValueError(f"AI Director did not return JSON: {raw[:200]}")
    return json.loads(m.group(0))


def beat_sheet_to_scene_json(sheet: dict, ratio: str = "9:16", fps: int = 60) -> dict:
    w, h = RATIOS.get(ratio, (1080, 1920))
    scenes_out = []
    for idx, sc in enumerate(sheet.get("scenes", [])[:5]):
        dark = (idx % 2 == 1) or sc.get("layout") in ("dark_kpi", "luxury_gold", "cinematic_bleed")
        bg = "#141519" if dark else "#faf9f5"
        fg = "#f8f9fc" if dark else "#1f1e1b"
        sub = "#a9b0bc" if dark else "#635f56"
        elems = [
            {"type": "pill", "text": str(sc.get("badge") or f"SCENE {idx + 1}"), "x": 0.5, "y": 0.22, "size": 26, "anim": "slide_up", "delay": 0.05},
            {"type": "text", "text": str(sc.get("headline") or "SS-Motion 1.0"), "x": 0.5, "y": 0.38, "size": 56, "color": fg, "weight": "bold", "anim": "spring_up", "delay": 0.16},
            {"type": "text", "text": str(sc.get("subline") or ""), "x": 0.5, "y": 0.52, "size": 30, "color": sub, "weight": "regular", "anim": "fade", "delay": 0.32},
        ]
        if sc.get("kpi_to") is not None:
            elems.append({
                "type": "counter", "from": 0, "to": float(sc["kpi_to"]),
                "suffix": str(sc.get("kpi_suffix") or ""), "x": 0.5, "y": 0.66,
                "size": 92, "color": "#c96442", "anim": "spring_up", "delay": 0.42,
            })
        if sc.get("cta"):
            elems.append({"type": "pill", "text": str(sc["cta"]), "x": 0.5, "y": 0.80, "size": 28, "anim": "slide_up", "delay": 0.58})
        elems.append({"type": "progress_bar", "x": 0.5, "y": 0.91, "w": 0.72, "h": 12, "fill": "#c96442", "delay": 0.1})
        scenes_out.append({"duration": 3.2, "background": bg, "transition": "fade", "elements": elems})
    return {"width": w, "height": h, "fps": fps, "background": "#faf9f5", "scenes": scenes_out}


def main() -> None:
    if len(sys.argv) < 2:
        print("Usage: python3 ai_director/director_cli.py \"<chủ đề video>\" [output.mp4] [ratio=9:16]")
        sys.exit(1)
    prompt = sys.argv[1]
    out_mp4 = pathlib.Path(sys.argv[2] if len(sys.argv) >= 3 else "ai_output.mp4").resolve()
    ratio = sys.argv[3] if len(sys.argv) >= 4 else "9:16"
    print(f"[AI Director] Generating beat-sheet for: {prompt} ({ratio})...")
    sheet = ask_director(prompt, ratio=ratio)
    scene_obj = beat_sheet_to_scene_json(sheet, ratio=ratio)
    scene_file = out_mp4.with_suffix(".scene.json")
    scene_file.write_text(json.dumps(scene_obj, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"[AI Director] Saved {scene_file}")

    native_bin = ROOT / "bin" / "ss-motion"
    if platform.system() == "Darwin" and native_bin.exists():
        cmd = [str(native_bin), str(scene_file), str(out_mp4)]
    else:
        cmd = [sys.executable, str(ROOT / "ss_motion.py"), str(scene_file), str(out_mp4)]
    subprocess.run(cmd, check=True)


if __name__ == "__main__":
    main()
