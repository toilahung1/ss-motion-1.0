# SS-Motion 1.0 — 140 KB Zero-Chrome Video Engine + Distilled AI Director

[English](README.en.md) | [Tiếng Việt](README.md)

> **A `140 KB` native replacement for Remotion (`~1.02 GB` + Headless Chrome + Node.js + FFmpeg). Renders `1080×1920 @ 60fps` H.264 MP4 motion graphics at `113.6 – 141.2 FPS` using `111.6 MB` peak RAM, bundled with our self-trained AI Director (`62` cycles, `64` Gold exemplars, `96.9/100` visual score). 100% offline on macOS, Windows & Linux.**

---

## 1. Benchmark vs. Remotion

| Metric | Remotion *(Reference)* | ZeroChrome *(Reference)* | **SS-Motion 1.0** |
| :--- | :---: | :---: | :---: |
| **Runtime Size** | `~1.02 GB` (Chromium + Node + FFmpeg) | `337 KB` | **`140 KB`** *(~7,400× smaller)* |
| **Browser / Node Dependency** | Headless Chrome + Node.js | None | **None (0 Chrome, 0 Node, 0 FFmpeg on macOS)** |
| **1080×1920 H.264 Render Speed** | `~5 – 15 FPS` | `22.35 FPS` (720p) | **`113.6 – 141.2 FPS`** (`2.12 – 2.64s` / 300 frames) |
| **First Frame Latency** | `~1,500 – 3,000 ms` | `47.8 ms` | **`6.9 – 10.5 ms`** |
| **Peak RAM (1080p60)** | `1,200 – 2,500 MB` | `~350 MB` | **`111.6 MB`** |
| **Audio / Voice / SFX Mixing** | External FFmpeg pipeline | None | **Built-in `AVMutableComposition` (Voice + Ducking BGM + SFX)** |
| **Bundled Trained AI Director** | None | None | **`scalesize-director:latest`** (62 cycles · 64 Gold · `96.9/100`) |
| **Platforms** | macOS / Windows / Linux | Linux x86-64 only | **macOS (Native Swift) + Windows 10/11 + Linux** |
| **License** | Paid commercial license (>3 seats) | MIT | **MIT (Free)** |

---

## 2. Live Demo Videos (No Download Required)

> **Watch Full HD 1080p60 + 48 kHz Audio directly in your browser:** [**Open Online Video Showcase →**](https://toilahung1.github.io/ss-motion-1.0/)

<table>
  <tr>
    <th align="center" width="50%">Demo 1 · 1080p60 Motion Graphics (5.0s · 113.6–141.2 FPS)</th>
    <th align="center" width="50%">Demo 2 · Open-Source Architecture Showcase (1.2x Voice · 58s)</th>
  </tr>
  <tr>
    <td align="center">
      <a href="https://toilahung1.github.io/ss-motion-1.0/">
        <img src="docs/demo_1080p60_preview.gif" width="280" alt="SS-Motion 1080p60 Live Preview" />
      </a>
      <br />
      <sub>Rendered from <code>examples/demo_scene.json</code> · <a href="https://toilahung1.github.io/ss-motion-1.0/">▶ Watch Full HD</a> · <a href="docs/demo_1080p60.mp4">MP4</a></sub>
    </td>
    <td align="center">
      <a href="https://toilahung1.github.io/ss-motion-1.0/">
        <img src="docs/demo_showcase_preview.gif" width="280" alt="SS-Motion Architecture Showcase Preview" />
      </a>
      <br />
      <sub>48 kHz VieNeu-TTS 1.2x + Auto-Ducking · <a href="https://toilahung1.github.io/ss-motion-1.0/">▶ Watch with Audio</a> · <a href="docs/demo_opensource_showcase_1_2x.mp4">MP4</a></sub>
    </td>
  </tr>
</table>

### Architecture Flowchart & System Mindmap
![SS-Motion 1.0 Architecture Flowchart](docs/diagrams/ss-motion-flowchart.png)

![SS-Motion 1.0 System Mindmap](docs/diagrams/ss-motion-mindmap.png)

---

## 3. Quick Install (Download & Install Only)

### Windows 10 / 11
1. Install Python 3.10+ (check **Add python.exe to PATH**).
2. Download ZIP or `git clone https://github.com/toilahung1/ss-motion-1.0.git`.
3. Double-click **`install_windows.bat`** to install dependencies and render `output_demo.mp4`.
4. Render any scene: `run.bat examples\demo_scene.json output.mp4`.
5. *(Optional AI Director)*: Install [Ollama](https://ollama.com/download/windows), then run `ai_director\install_director.bat`.

### macOS (Native 140 KB Binary)
```bash
git clone https://github.com/toilahung1/ss-motion-1.0.git
cd ss-motion-1.0
./run.sh examples/demo_scene.json output.mp4
```

### Linux
```bash
pip install -r requirements.txt
python3 ss_motion.py examples/demo_scene.json output.mp4
```

---

## 4. Bundled Trained AI Director (`ai_director/`)

Includes `Modelfile`, `learned_rules.json` (6 WCAG & layout rules), `director_memory.jsonl` (64 Gold exemplars), `training_summary.json` (62 cycles, 96.9/100 avg score), and `director_cli.py`.

## Distribution Policy
Read-only distribution (download & install only; no external edits or uploads). MIT License.
