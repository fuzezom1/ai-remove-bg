"""
智能抠图后端服务
使用 rembg 实现真正的 AI 抠图
"""

import os
import io
import base64
from flask import Flask, request, jsonify
from flask_cors import CORS
from PIL import Image
from rembg import remove

app = Flask(__name__)
# 允许所有来源的跨域请求
CORS(app, resources={r"/*": {"origins": "*"}})

@app.route('/')
def index():
    return jsonify({
        'status': 'ok',
        'message': '智能抠图API服务运行中',
        'endpoints': {
            '/api/remove-bg': 'POST - 移除背景 (支持 form-data 和 json)',
            '/api/health': 'GET - 健康检查'
        }
    })


@app.route('/api/health')
def health():
    return jsonify({'status': 'healthy'})


@app.route('/api/remove-bg', methods=['POST', 'OPTIONS'])
def remove_background():
    # 处理 OPTIONS 预检请求
    if request.method == 'OPTIONS':
        return jsonify({'status': 'ok'}), 200
    
    try:
        # 检查是否是 form-data 格式（文件上传）
        if request.files and 'image' in request.files:
            file = request.files['image']
            input_image = Image.open(file.stream)
            print(f"[FormData] 处理图片: {input_image.size}")
        
        # 检查是否是 JSON 格式（base64）
        elif request.is_json:
            data = request.get_json()
            if not data or 'image' not in data:
                return jsonify({'success': False, 'error': '请提供图片数据'}), 400
            
            image_data = data['image']
            # 移除 data:image/xxx;base64, 前缀
            if ',' in image_data:
                image_data = image_data.split(',')[1]
            
            # 解码 base64
            image_bytes = base64.b64decode(image_data)
            input_image = Image.open(io.BytesIO(image_bytes))
            print(f"[JSON] 处理图片: {input_image.size}")
        
        else:
            return jsonify({'success': False, 'error': '请上传图片文件或提供base64数据'}), 400
        
        # 使用 rembg 移除背景
        output_image = remove(input_image)
        print("处理完成!")
        
        # 转换为 PNG bytes
        output_buffer = io.BytesIO()
        output_image.save(output_buffer, format='PNG')
        output_buffer.seek(0)
        
        # 返回图片文件
        from flask import send_file
        return send_file(
            output_buffer,
            mimetype='image/png',
            as_attachment=False,
            download_name='removed-bg.png'
        )
        
    except Exception as e:
        print(f'Error: {str(e)}')
        import traceback
        traceback.print_exc()
        return jsonify({
            'success': False,
            'error': str(e)
        }), 500


if __name__ == '__main__':
    print('=' * 50)
    print('  智能抠图 API 服务')
    print('  使用 rembg AI 模型')
    print('=' * 50)
    print()
    print('服务地址: http://localhost:5000')
    print()
    print('按 Ctrl+C 停止服务')
    print()
    
    app.run(host='0.0.0.0', port=5000, debug=False, threaded=True)
