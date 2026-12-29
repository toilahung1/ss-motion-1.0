# SS-Motion 1.0 — Zero-Chrome 119 KB Video Engine (1080p @ 141 FPS)

[English](README.en.md) | [Tiếng Việt](README.md)

> **Thay thế Remotion (`1.02 GB` + Headless Chrome) bằng 1 file thực thi chỉ `119 KB` — render trực tiếp video motion graphics `1080×1920` 60fps kèm mã hóa H.264 MP4 ở tốc độ `141.2 FPS` (`2.12 giây` cho 300 frames), 0đ Offline, hỗ trợ macOS, Windows & Linux.**

---

## 1. Benchmark thực tế (Apple Silicon M1 Pro)

Đo trực tiếp trên kịch bản mẫu [examples/demo_scene.json](examples/demo_scene.json) (`1080×1920` dọc 9:16, `60 fps`, `300 frames`, 2 cảnh crossfade + kinetic typography tiếng Việt + KPI counter + ảnh Ken Burns + progress bar):

| Engine | Kích thước thực thi | Phụ thuộc Chrome / Node | Tốc độ xuất MP4 H.264 | Frame 1080p đầu tiên | Nền tảng |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Remotion** *(tham chiếu)* | 1.02 GB | Cần Headless Chrome + Node | ~5–15 fps | ~1,500+ ms | Đa nền tảng |
| **ZeroChrome** *(tham chiếu)* | 337 KB | Không | 22.35 fps (720p) | 47.8 ms | Chỉ Linux x86-64 |
| **SS-Motion 1.0 (Native macOS)** | **119 KB** | **Không (0 dependency)** | **141.2 fps (1080×1920)** | **6.9 ms** | **macOS (Native) + Win/Linux** |

---

## 2. Tại sao chỉ nặng `119 KB` mà nhanh `141.2 FPS`?

- **Bỏ hoàn toàn Headless Chrome, Node.js, Electron & FFmpeg**: Trên macOS, `SS-Motion 1.0` biên dịch trực tiếp từ Swift (`src/main.swift`) sang 1 binary native `119 KB` dùng **CoreGraphics + CoreText** (vẽ vector, bóng đổ mềm, chữ tiếng Việt UTF-8 sắc nét) và **AVAssetWriter Hardware VideoToolbox** (mã hóa H.264 phần cứng trực tiếp không qua bước trung gian).
- **Kịch bản JSON chuẩn hóa (`scene.json`)**: Hỗ trợ `text`, `pill`, `card`, `counter` (đếm số động), `image` (Ken Burns zoom), `progress_bar`, chuyển cảnh `fade` và các hàm easing `spring_up`, `slide_up`, `scale_in`.
- **Chạy đa nền tảng**:
  - **macOS**: Binary native `119 KB` (`./run.sh`).
  - **Windows / Linux**: Runner Python gọn nhẹ (`ss_motion.py` / `run.bat`) dùng chung 100% schema `scene.json`.

---

## 3. Chạy thử trong 30 giây

### Trên macOS (Tự biên dịch binary `119 KB` & render demo `1080×1920`)
```bash
git clone https://github.com/toilahung1/ss-motion-1.0.git
cd ss-motion-1.0
./run.sh examples/demo_scene.json output.mp4
```

### Trên Windows
```bat
git clone https://github.com/toilahung1/ss-motion-1.0.git
cd ss-motion-1.0
run.bat examples\demo_scene.json output.mp4
```

### Trên Linux
```bash
pip install pillow opencv-python numpy
python3 ss_motion.py examples/demo_scene.json output.mp4
```

## License
MIT License — tự do sử dụng, chỉnh sửa và tích hợp cho các pipeline dựng video quảng cáo/TikTok/Reels tự động.
