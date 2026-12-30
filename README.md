# SS-Motion 1.0 — Lõi Dựng Video 140 KB (Zero-Chrome) + AI Director Đã Tự Huấn Luyện

[English](README.en.md) | [Tiếng Việt](README.md)

> **Thay thế hoàn toàn Remotion (`~1.02 GB` + Headless Chrome + Node.js + FFmpeg) bằng 1 file thực thi native chỉ `140 KB` — dựng trực tiếp video motion graphics Full HD `1080×1920 @ 60fps` mã hóa H.264 phần cứng ở tốc độ `113.6 – 141.2 FPS`, RAM chỉ `111.6 MB`, kèm sẵn bộ AI Director đã tự train 62 chu kỳ (`64` mẫu Gold, điểm thẩm định thị giác `96.9/100`), chạy 100% Offline trên macOS, Windows & Linux.**

---

## 1. Video Demo Mã Nguồn

| Video Demo | Nội dung | Thời lượng / Định dạng | Tệp |
| :--- | :--- | :---: | :--- |
| **Demo Motion 1080p60** | Render trực tiếp từ `examples/demo_scene.json` (kinetic typography tiếng Việt, KPI counter, ảnh Ken Burns, progress bar) | 5.0s · `1080×1920` · 60fps | [docs/demo_1080p60.mp4](docs/demo_1080p60.mp4) |
| **Video Giới Thiệu Mã Nguồn (Giọng đọc 1.2x)** | Thuyết minh tiếng Việt tốc độ 1.2x bằng VieNeu-TTS 48 kHz + nhạc nền ducking giới thiệu kiến trúc mã nguồn mở SS-Motion & SS-Image | 58.0s · MP4 H.264 | [docs/demo_opensource_showcase_1_2x.mp4](docs/demo_opensource_showcase_1_2x.mp4) |

---

## 2. Bảng So Sánh Chi Tiết Với Mã Nguồn Gốc (Remotion)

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

## 3. Giải Thích Kiến Trúc & Kỹ Thuật Tối Ưu

### 3.1. Tại sao SS-Motion 1.0 nhỏ hơn Remotion 7,400 lần nhưng nhanh gấp 10–20 lần?
Remotion hoạt động bằng cách mở cả một trình duyệt **Headless Chromium**, chạy server React, render DOM → chụp ảnh màn hình từng frame → pipe ảnh PNG/JPEG qua **FFmpeg** để nén MP4. Điều này gây nút cổ chai cực lớn về RAM và I/O.

**SS-Motion 1.0** loại bỏ hoàn toàn tầng trình duyệt:
1. **Đầu vào chuẩn hóa (`scene.json`)**: Định nghĩa trực tiếp danh sách cảnh (`scenes`), lớp nền (màu, ảnh Ken Burns, hoặc **video `.mp4/.mov` gốc**), các thành phần động (`text`, `pill`, `card`, `counter`, `progress_bar`), hàm chuyển động vật lý (`spring_up`, `slide_up`, `scale_in`, `fade`) và timeline âm thanh (`voiceover`, `bgm`, `sfx_events`).
2. **Vẽ trực tiếp vào bộ đệm GPU/CPU (`CVPixelBuffer` 32BGRA)**: Trên macOS (`src/main.swift`), engine gọi thẳng **CoreGraphics + CoreText** vẽ chữ tiếng Việt UTF-8 chống răng cưa, bóng đổ mềm và bo góc ngay trên `CVPixelBufferPool` tái sử dụng (zero allocation per frame).
3. **Nén H.264 phần cứng trực tiếp (`AVAssetWriter` + VideoToolbox)**: Đẩy `CVPixelBuffer` thẳng vào bộ mã hóa H.264 phần cứng của Apple Silicon — không ghi file ảnh tạm ra ổ cứng, không cần FFmpeg.
4. **Hậu kỳ âm thanh 1 bước (`AVMutableComposition`)**: Tự động lặp nhạc nền (`bgm`), giảm âm lượng nhạc nền khi có giọng đọc (*audio ducking*), và chèn chính xác các hiệu ứng SFX theo giây.
5. **Biên dịch siêu gọn**: Biên dịch với cờ `swiftc -O -whole-module-optimization` và `strip -x` giúp file thực thi chỉ còn **`140 KB`**.

### 3.2. Cách tối ưu tốc độ trên Windows & Linux (`ss_motion.py`)
- Dùng chung 100% chuẩn kịch bản `scene.json` với bản macOS.
- Cache ảnh nền & font chữ trong RAM (không đọc lại đĩa mỗi frame).
- Xuất trực tiếp qua `cv2.VideoWriter` (`avc1` H.264 phần cứng nếu hệ thống có codec, tự fallback sang `mp4v`).
- **Mẹo tăng tốc thêm trên Windows**:
  - Đặt `fps: 30` trong `scene.json` nếu chỉ cần đăng Facebook/TikTok cơ bản (giảm 50% thời gian render).
  - Bật `scalesize-director:latest` trên GPU NVIDIA/AMD qua Ollama Windows để sinh kịch bản JSON chỉ mất 1–3 giây.

---

## 4. Tích Hợp AI Director Đã Tự Huấn Luyện (`ai_director/`)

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

## 5. Hướng Dẫn Cài Đặt (Chỉ Tải Về & Cài Đặt)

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

## 6. Chính Sách Khoá Chỉnh Sửa & Phát Hành

Kho mã nguồn này được **khoá chỉnh sửa trực tiếp và khoá upload từ bên ngoài** — chỉ phục vụ **tải về và cài đặt** (xem [CONTRIBUTING.md](CONTRIBUTING.md) và [.github/CODEOWNERS](.github/CODEOWNERS)).

## License
MIT License — Miễn phí sử dụng thương mại và cá nhân.
