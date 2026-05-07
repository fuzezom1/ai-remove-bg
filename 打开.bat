@echo off
chcp 65001 >nul
echo 正在启动智能抠图服务...
echo.

:: 启动后端服务（后台）
start /b python server\app.py

:: 等待后端启动
timeout /t 2 /nobreak >nul

:: 启动前端并打开浏览器
start http://localhost:8888
python -m http.server 8888
