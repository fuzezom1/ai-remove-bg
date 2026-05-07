@echo off
chcp 65001 >nul
title 智能抠图大师
echo.
echo ╔══════════════════════════════════════════════════════════╗
echo ║                                                          ║
echo ║              🎨 智能抠图大师 启动中...                   ║
echo ║                                                          ║
echo ╚══════════════════════════════════════════════════════════╝
echo.

:: 检查 Python
python --version >nul 2>&1
if errorlevel 1 (
    echo ❌ 未检测到 Python，请先安装 Python 3.8+
    echo    下载地址: https://www.python.org/downloads/
    pause
    exit /b 1
)

echo ✅ Python 已安装
echo.

:: 安装依赖（首次运行）
if not exist "server\venv" (
    echo 📦 首次运行，正在安装依赖...
    cd server
    python -m venv venv
    call venv\Scripts\activate.bat
    pip install flask flask-cors pillow rembg -i https://pypi.tuna.tsinghua.edu.cn/simple
    cd ..
    echo ✅ 依赖安装完成
    echo.
)

:: 启动后端服务
echo 🚀 启动后端服务...
cd server
call venv\Scripts\activate.bat
start /b python app.py >nul 2>&1
cd ..

:: 等待后端启动
timeout /t 3 /nobreak >nul

:: 检查后端是否启动成功
curl -s http://127.0.0.1:5000/api/health >nul 2>&1
if errorlevel 1 (
    echo ⚠️  后端启动中，请稍等...
    timeout /t 5 /nobreak >nul
)

echo ✅ 后端服务已启动
echo.

:: 启动前端服务
echo 🚀 启动前端服务...
start /b python -m http.server 8888 >nul 2>&1

timeout /t 2 /nobreak >nul
echo ✅ 前端服务已启动
echo.

echo ══════════════════════════════════════════════════════════
echo.
echo    🌐 正在打开浏览器...
echo.
echo    如果浏览器没有自动打开，请手动访问：
echo    http://localhost:8888
echo.
echo ══════════════════════════════════════════════════════════
echo.

:: 打开浏览器
start http://localhost:8888

:: 保持窗口打开
echo 服务运行中，请勿关闭此窗口...
echo 按 Ctrl+C 停止服务
pause >nul
