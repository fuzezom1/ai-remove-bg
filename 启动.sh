#!/bin/bash

echo ""
echo "╔══════════════════════════════════════════════════════════╗"
echo "║                                                          ║"
echo "║            🎨 智能抠图大师 - AI抠图工具                  ║"
echo "║                                                          ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# 检查 Python
if ! command -v python3 &> /dev/null; then
    echo "❌ 未检测到 Python，请先安装 Python 3.8+"
    echo "   下载地址: https://www.python.org/downloads/"
    exit 1
fi

echo "✅ Python 已安装"
echo ""

# 进入服务器目录
cd "$SCRIPT_DIR/server"

# 检查是否已安装依赖
if [ ! -d "venv" ]; then
    echo "📦 首次运行，正在安装依赖..."
    echo "   这可能需要几分钟，请耐心等待..."
    echo ""
    
    python3 -m venv venv
    source venv/bin/activate
    pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
    
    echo ""
    echo "✅ 依赖安装完成"
    echo ""
fi

# 激活虚拟环境
source venv/bin/activate

echo "🚀 正在启动服务..."
echo ""
echo "══════════════════════════════════════════════════════════"
echo ""
echo "   🌐 前端界面: http://localhost:8080"
echo "   🔧 后端API:  http://localhost:5000"
echo ""
echo "   使用方法:"
echo "   1. 打开浏览器访问 http://localhost:8080"
echo "   2. 点击'抠图工具'标签"
echo "   3. 上传图片，等待AI处理"
echo "   4. 下载抠图结果"
echo ""
echo "   按 Ctrl+C 停止服务"
echo ""
echo "══════════════════════════════════════════════════════════"
echo ""

# 启动后端服务（后台运行）
python app.py &
BACKEND_PID=$!

# 等待后端启动
sleep 3

# 启动前端服务
cd "$SCRIPT_DIR"
python3 -m http.server 8080

# 清理
kill $BACKEND_PID 2>/dev/null
