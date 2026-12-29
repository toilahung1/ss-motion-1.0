@echo off
setlocal
set SCENE=%~1
set OUT=%~2
if "%SCENE%"=="" set SCENE=examples\demo_scene.json
if "%OUT%"=="" set OUT=output.mp4
if not exist ".venv\Scripts\python.exe" (
  python -m venv .venv
  call .venv\Scripts\activate.bat
  pip install --no-cache-dir pillow opencv-python numpy
) else (
  call .venv\Scripts\activate.bat
)
python ss_motion.py "%SCENE%" "%OUT%"
