# SS-Motion 1.0 — Lõi Dựng Video 140 KB (Zero-Chrome) + AI Director Đã Tự Huấn Luyện

[English](README.en.md) | [Tiếng Việt](README.md)

> **Thay thế hoàn toàn Remotion (`~1.02 GB` + Headless Chrome + Node.js + FFmpeg) bằng 1 file thực thi native chỉ `140 KB` — dựng trực tiếp video motion graphics Full HD `1080×1920 @ 60fps` mã hóa H.264 phần cứng ở tốc độ `113.6 – 141.2 FPS`, RAM chỉ `111.6 MB`, kèm sẵn bộ AI Director đã tự train 62 chu kỳ (`64` mẫu Gold, điểm thẩm định thị giác `96.9/100`), chạy 100% Offline trên macOS, Windows & Linux.**

---

## 1. Video Demo Trực Tiếp (Không Cần Tải Về)

> **Xem Full HD 1080p60 + Âm thanh 48 kHz trực tiếp trên trình duyệt (không cần tải):** [**Mở Trình Phát Video Online →**](https://toilahung1.github.io/ss-motion-1.0/)

<table>
  <tr>
    <th align="center" width="50%">Demo 1 · Motion Graphics 1080p60 (5.0s · 113.6–141.2 FPS)</th>
    <th align="center" width="50%">Demo 2 · Giới Thiệu Mã Nguồn Mở (Giọng Việt 1.2x · 58s)</th>
  </tr>
  <tr>
    <td align="center">
      <a href="https://toilahung1.github.io/ss-motion-1.0/" title="Xem Full HD 1080p60 trực tiếp">
        <img src="docs/demo_1080p60_preview.gif" width="280" alt="Demo SS-Motion 1080p60 trực tiếp" />
      </a>
      <br />
      <sub>Render từ <code>examples/demo_scene.json</code> · <a href="https://toilahung1.github.io/ss-motion-1.0/">▶ Xem Full HD</a> · <a href="docs/demo_1080p60.mp4">Tải MP4 (4.5 MB)</a></sub>
    </td>
    <td align="center">
      <a href="https://toilahung1.github.io/ss-motion-1.0/" title="Xem Full HD + Giọng đọc 1.2x trực tiếp">
        <img src="docs/demo_showcase_preview.gif" width="280" alt="Demo Giới Thiệu Mã Nguồn Mở SS-Motion" />
      </a>
      <br />
      <sub>VieNeu-TTS 48 kHz 1.2x + Auto-Ducking · <a href="https://toilahung1.github.io/ss-motion-1.0/">▶ Xem Full HD + Âm thanh</a> · <a href="docs/demo_opensource_showcase_1_2x.mp4">Tải MP4 (5.0 MB)</a></sub>
    </td>
  </tr>
</table>

---

## 2. Flowchart Kiến Trúc & Mindmap Hệ Sinh Thái Chi Tiết

### 2.1. Flowchart Luồng Xử Lý Zero-Chrome & Vòng Lặp AI Director Tự Học
![SS-Motion 1.0 Architecture Flowchart](docs/diagrams/ss-motion-flowchart.png)

<details>
<summary>Xem thêm bản Flowchart tương tác (Mermaid)</summary>

```mermaid
flowchart TB
    IN["Bước 1 · Đầu vào\nPrompt / Trend TikTok / Ảnh / Video Upload\n(6 tỷ lệ: 9:16, 16:9, 4:5, 1:1, 3:4, 21:9)"]
    AI["Bước 2 · AI Director Đã Tự Train\nscalesize-director:latest\n64 mẫu Gold (bge-m3 RAG) · 6 quy tắc · 96.9/100"]
    LOOP["Vòng lặp tự học 0 token\n62 chu kỳ · qwen3-vl chấm từng frame"]
    JSON["Bước 3 · Unified Scene Graph\nscene.json (Scenes · Layers · Spring/Slide · Audio Map)"]
    MAC["Bước 4A · macOS Native (140 KB)\nSwift + CoreGraphics + CVPixelBufferPool\nVideoToolbox H.264 · 113–141 FPS · 111.6 MB RAM"]
    WIN["Bước 4B · Windows / Linux\nss_motion.py · Pillow + RAM Cache\nOpenCV H.264 (install_windows.bat)"]
    AUD["Bước 4C · Hậu Kỳ Âm Thanh\nVieNeu-TTS 48 kHz 1.2x\nAVMutableComposition Auto-Ducking + Meme SFX"]
    OUT["Bước 5 · Thành Phẩm MP4 1080p60 H.264\n2.12–2.64 giây / 300 frames · Nhanh hơn Remotion 10–20×"]

    IN --> AI
    AI --> JSON
    AI -.-> LOOP -.-> AI
    JSON --> MAC
    JSON --> WIN
    JSON --> AUD
    MAC --> OUT
    WIN --> OUT
    AUD --> OUT
```

</details>

### 2.2. Mindmap Hệ Sinh Thái SS-Motion 1.0
![SS-Motion 1.0 System Mindmap](docs/diagrams/ss-motion-mindmap.png)

<details>
<summary>Xem thêm bản Mindmap tương tác (Mermaid)</summary>

```mermaid
mindmap
  root((SS-Motion 1.0\n140 KB Zero-Chrome))
    1. Lõi Native 140 KB
      0 Chrome / 0 Node / 0 FFmpeg
      CoreGraphics + CoreText UTF-8
      CVPixelBufferPool Zero-Alloc
      AVAssetWriter + VideoToolbox H.264
    2. AI Director Tự Học
      scalesize-director:latest
      62 chu kỳ tự train 0 token
      64 Gold Exemplars bge-m3 RAG
      qwen3-vl chấm điểm TB 96.9/100
      6 quy tắc biên tập WCAG
    3. So Sánh Remotion
      140 KB vs 1.02 GB nhỏ hơn 7400x
      113-141 FPS vs 5-15 FPS
      10.5 ms vs 2000 ms Frame đầu
      111.6 MB vs 1.2-2.5 GB RAM
      MIT 0đ vĩnh viễn
    4. Khung Hình & Hiệu Ứng
      6 tỷ lệ 9:16 16:9 4:5 1:1 3:4 21:9
      6 bố cục Editorial
      Ảnh Ken Burns & Video Upload
      spring_up / slide_up / scale_in
    5. Giọng Đọc & Âm Thanh
      VieNeu-TTS v3 Turbo 48 kHz
      Tốc độ 1.2x giữ cao độ tự nhiên
      Auto-Ducking BGM + Meme SFX
    6. Đa Nền Tảng & Khoá
      Windows 1-click install_windows.bat
      macOS Native ./run.sh
      Linux Python
      GitHub Branch Lock Read-Only
```

</details>

---

## 3. Bảng So Sánh Chi Tiết Với Mã Nguồn Gốc (Remotion)

| Tiêu chí kỹ thuật | Remotion *(Source gốc tham chiếu)* | ZeroChrome *(Tham chiếu)* | **SS-Motion 1.0 (ScaleSize)** |
| :--- | :---: | :---: | :---: |
| **Dung lượng lõi thực thi** | `~1.02 GB` (Chromium + Node + FFmpeg + `node_modules`) | `337 KB` | **`140 KB`** *(nhỏ hơn ~7,400 lần so với Remotion)* |
| **Phụ thuộc trình duyệt / Node** | Bắt buộc Headless Chrome + Node.js + React bundler | Không | **Không (0 Chrome, 0 Node, 0 FFmpeg trên macOS)** |
| **Tốc độ xuất 1080×1920 H.264** | `~5 – 15 FPS` (chụp từng frame DOM qua DevTools) | `22.35 FPS` (chỉ 720p) | **`113.6 – 141.2 FPS`** (`2.12 – 2.64 giây` / 300 frames) |
| **Độ trễ Frame đầu tiên** | `~1,500 – 3,000 ms` (khởi động Chrome + Webpack) | `47.8 ms` | **`6.9 – 10.5 ms`** |
| **RAM tiêu thụ đỉnh (1080p60)** | `1,200 – 2,500 MB` | `~350 MB` | **`111.6 MB`** *(tiết kiệm >10 lần RAM)* |
| **Mã hóa H.264 phần cứng** | Qua FFmpeg CPU (hoặc cấu hình phức tạp) | Software | **VideoToolbox Hardware trực tiếp (macOS)** / OpenCV (Win/Linux) |
| **Tỷ lệ khung hình & Bố cục** | Tự code từng React component CSS | Thủ công | **6 tỷ lệ** (`9:16`, `16:9`, `4:5`, `1:1`, `3:4`, `21:9`) & **6 bố cục Editorial** |
| **Trộn Âm Thanh (Voice + BGM + SFX)** | Phải ghép thêm FFmpeg pipeline riêng | Không có | **Tích hợp sẵn** `AVMutableComposition` (Voiceover + Auto-Ducking BGM + Meme SFX) |
| **AI Đạo Diễn tự huấn luyện** | Không có sẵn | Không có | **Tích hợp sẵn `scalesize-director:latest`** (62 chu kỳ, 64 mẫu Gold, TB `96.9/100`) |
| **Nền tảng hỗ trợ** | macOS / Windows / Linux | Chỉ Linux x86-64 | **macOS (Native Swift) + Windows 10/11 + Linux** |
| **Bản quyền & Chi phí** | Commercial License tốn phí cho doanh nghiệp (>3 người) | MIT | **MIT License — 0đ vĩnh viễn** |

---

## 4. Giải Thích Kiến Trúc & Kỹ Thuật Tối Ưu

### 4.1. Tại sao SS-Motion 1.0 nhỏ hơn Remotion 7,400 lần nhưng nhanh gấp 10–20 lần?
Remotion hoạt động bằng cách mở cả một trình duyệt **Headless Chromium**, chạy server React, render DOM → chụp ảnh màn hình từng frame → pipe ảnh PNG/JPEG qua **FFmpeg** để nén MP4. Điều này gây nút cổ chai cực lớn về RAM và I/O.

**SS-Motion 1.0** loại bỏ hoàn toàn tầng trình duyệt:
1. **Đầu vào chuẩn hóa (`scene.json`)**: Định nghĩa trực tiếp danh sách cảnh (`scenes`), lớp nền (màu, ảnh Ken Burns, hoặc **video `.mp4/.mov` gốc**), các thành phần động (`text`, `pill`, `card`, `counter`, `progress_bar`), hàm chuyển động vật lý (`spring_up`, `slide_up`, `scale_in`, `fade`) và timeline âm thanh (`voiceover`, `bgm`, `sfx_events`).
2. **Vẽ trực tiếp vào bộ đệm GPU/CPU (`CVPixelBuffer` 32BGRA)**: Trên macOS (`src/main.swift`), engine gọi thẳng **CoreGraphics + CoreText** vẽ chữ tiếng Việt UTF-8 chống răng cưa, bóng đổ mềm và bo góc ngay trên `CVPixelBufferPool` tái sử dụng (zero allocation per frame).
3. **Nén H.264 phần cứng trực tiếp (`AVAssetWriter` + VideoToolbox)**: Đẩy `CVPixelBuffer` thẳng vào bộ mã hóa H.264 phần cứng của Apple Silicon — không ghi file ảnh tạm ra ổ cứng, không cần FFmpeg.
4. **Hậu kỳ âm thanh 1 bước (`AVMutableComposition`)**: Tự động lặp nhạc nền (`bgm`), giảm âm lượng nhạc nền khi có giọng đọc (*audio ducking*), và chèn chính xác các hiệu ứng SFX theo giây.
5. **Biên dịch siêu gọn**: Biên dịch với cờ `swiftc -O -whole-module-optimization` và `strip -x` giúp file thực thi chỉ còn **`140 KB`**.

### 4.2. Cách tối ưu tốc độ trên Windows & Linux (`ss_motion.py`)
- Dùng chung 100% chuẩn kịch bản `scene.json` với bản macOS.
- Cache ảnh nền & font chữ trong RAM (không đọc lại đĩa mỗi frame).
- Xuất trực tiếp qua `cv2.VideoWriter` (`avc1` H.264 phần cứng nếu hệ thống có codec, tự fallback sang `mp4v`).
- **Mẹo tăng tốc thêm trên Windows**:
  - Đặt `fps: 30` trong `scene.json` nếu chỉ cần đăng Facebook/TikTok cơ bản (giảm 50% thời gian render).
  - Bật `scalesize-director:latest` trên GPU NVIDIA/AMD qua Ollama Windows để sinh kịch bản JSON chỉ mất 1–3 giây.

---

## 5. Tích Hợp AI Director Đã Tự Huấn Luyện (`ai_director/`)

Toàn bộ kết quả tự huấn luyện (Self-Training Loop, **0 token cloud**) đã được đóng gói sẵn bên trong thư mục [`ai_director/`](ai_director/):

- **Thành tích huấn luyện thực tế** ([`ai_director/training_summary.json`](ai_director/training_summary.json)):
  - **62 chu kỳ tự train liên tục** từ các luồng trend thực tế (TikTok VN/Global, thương mại điện tử, công nghệ).
  - **64 mẫu kịch bản chuẩn Gold** kèm vector embedding `bge-m3` 1024 chiều ([`ai_director/director_memory.jsonl`](ai_director/director_memory.jsonl)).
  - **Điểm thẩm định thị giác trung bình: `96.9 / 100`** (kiểm duyệt từng frame bằng model thị giác `qwen3-vl:4b-instruct`).
  - **6 quy tắc biên tập đã chưng cất** ([`ai_director/learned_rules.json`](ai_director/learned_rules.json)): giới hạn 22–26 ký tự/dòng tự ngắt `\n`, giãn cách dọc `delta_y >= 0.11` chống đè chữ, xen kẽ nền sáng `#faf9f5` / tối `#141519`, độ tương phản WCAG `>= 4.5:1`, khớp nhịp lời bình tiếng Việt.
- **Khôi phục model AI đã train bằng 1 lệnh**:
  - **Windows**: Chạy [`ai_director\install_director.bat`](ai_director/install_director.bat)
  - **macOS / Linux**: Chạy `./ai_director/install_director.sh`
- **Tự sinh kịch bản & xuất video bằng 1 câu lệnh**:
  ```bash
  python3 ai_director/director_cli.py "Ra mắt serum phục hồi da giảm 40%" output_ai.mp4 9:16
  ```

---

## 6. Hướng Dẫn Cài Đặt (Chỉ Tải Về & Cài Đặt)

### Trên Windows 10 / 11 (Khuyên dùng)
1. Cài **Python 3.10+** từ [python.org](https://www.python.org/downloads/windows/) *(nhớ tick chọn **"Add python.exe to PATH"**)*.
2. Tải kho mã nguồn (bấm **Code → Download ZIP** hoặc `git clone https://github.com/toilahung1/ss-motion-1.0.git`).
3. Giải nén và **bấm đúp vào file `install_windows.bat`** — trình cài đặt sẽ tự tạo `.venv`, cài `pillow`, `opencv-python`, `numpy` và xuất thử `output_demo.mp4`.
4. Render video từ bất kỳ kịch bản nào:
   ```bat
   run.bat examples\demo_scene.json video_cua_ban.mp4
   ```
5. *(Tùy chọn bật AI Đạo Diễn)*: Cài [Ollama cho Windows](https://ollama.com/download/windows), sau đó bấm đúp `ai_director\install_director.bat`.

### Trên macOS (Apple Silicon / Intel — Native `140 KB`)
```bash
git clone https://github.com/toilahung1/ss-motion-1.0.git
cd ss-motion-1.0
./run.sh examples/demo_scene.json output.mp4
```

### Trên Linux
```bash
git clone https://github.com/toilahung1/ss-motion-1.0.git
cd ss-motion-1.0
pip install -r requirements.txt
python3 ss_motion.py examples/demo_scene.json output.mp4
```

---

## 7. Chính Sách Khoá Chỉnh Sửa & Phát Hành

Kho mã nguồn này được **khoá chỉnh sửa trực tiếp và khoá upload từ bên ngoài** — chỉ phục vụ **tải về và cài đặt** (xem [CONTRIBUTING.md](CONTRIBUTING.md) và [.github/CODEOWNERS](.github/CODEOWNERS)).

## License
MIT License — Miễn phí sử dụng thương mại và cá nhân.
