@echo off
setlocal
cd /d "%~dp0"
echo ============================================================
echo   SS-Motion 1.0 - Cai dat tu dong cho Windows 10 / 11
echo   Zero-Chrome Video Engine + AI Director (Da huan luyen)
echo ============================================================
echo.

where python >nul 2>nul
if errorlevel 1 (
  echo [LOI] Khong tim thay Python 3.10+ trong PATH!
  echo       Hay tai Python tai https://www.python.org/downloads/windows/
  echo       (Nho tich chon "Add python.exe to PATH" khi cai).
  pause
  exit /b 1
)

echo [1/3] Khoi tao moi truong ao (.venv)...
if not exist ".venv\Scripts\python.exe" (
  python -m venv .venv
)
call .venv\Scripts\activate.bat

echo [2/3] Cai dat thu vien Pillow, OpenCV, NumPy (khong can Chrome/Node)...
pip install --upgrade pip --quiet
pip install --no-cache-dir -r requirements.txt

echo [3/3] Chay render thu video demo 1080x1920...
python ss_motion.py examples\demo_scene.json output_demo.mp4

echo.
echo ============================================================
echo [OK] Cai dat thanh cong! Video mau da xuat tai: output_demo.mp4
echo.
echo Cach su dung nhanh:
echo   run.bat examples\demo_scene.json video_cua_ban.mp4
echo.
echo (Tuy chon) De cai AI Director (62 chu ky train, 64 mau Gold):
echo   Chay file: ai_director\install_director.bat
echo ============================================================
pause
