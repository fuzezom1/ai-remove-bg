@echo off
title AI Remove Background

echo.
echo ==========================================
echo    AI Remove Background - Starting
echo ==========================================
echo.

python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python not found. Please install Python 3.8+
    echo Download: https://www.python.org/downloads/
    pause
    exit /b 1
)

echo [OK] Python installed
echo.

if not exist "server\venv" (
    echo Installing dependencies for first run...
    cd server
    python -m venv venv
    call venv\Scripts\activate.bat
    pip install flask flask-cors pillow rembg
    cd ..
    echo [OK] Dependencies installed
    echo.
)

echo Starting backend server...
cd server
call venv\Scripts\activate.bat
start /b python app.py >nul 2>&1
cd ..

timeout /t 3 /nobreak >nul
echo [OK] Backend started
echo.

echo Starting frontend server...
start /b python -m http.server 8888 >nul 2>&1
timeout /t 2 /nobreak >nul
echo [OK] Frontend started
echo.

echo ==========================================
echo.
echo Opening browser...
echo If not opened automatically, visit:
echo http://localhost:8888
echo.
echo ==========================================
echo.

start http://localhost:8888

echo Server running. Do not close this window.
pause
