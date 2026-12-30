@echo off
setlocal
cd /d "%~dp0"
echo [SS-Motion AI Director] Checking Ollama on Windows...
where ollama >nul 2>nul
if errorlevel 1 (
  echo [!] Ollama chua duoc cai dat.
  echo     Vui long tai mien phi tai: https://ollama.com/download/windows
  echo     Sau khi cai xong, chay lai file nay.
  pause
  exit /b 1
)
echo [1/3] Tai base model qwen3-vl:4b-instruct...
ollama pull qwen3-vl:4b-instruct
echo [2/3] Tai embedding model bge-m3 (tuy chon cho RAG)...
ollama pull bge-m3:latest
echo [3/3] Khoi tao model da huan luyen scalesize-director:latest...
ollama create scalesize-director:latest -f Modelfile
echo.
echo [OK] Hoan tat! Da tich hop AI Director (62 chu ky train, 64 mau Gold, diem TB 96.9/100).
pause
