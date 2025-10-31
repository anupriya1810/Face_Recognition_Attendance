from flask import Blueprint, request, jsonify
import base64
import cv2
import numpy as np
from io import BytesIO
from PIL import Image
from recognition import detect_faces, extract_embedding

camera_bp = Blueprint('camera', __name__)

@camera_bp.route('/api/process-image', methods=['POST'])
def process_image():
    try:
        # Get base64 image from request
        data = request.get_json()
        if not data or 'image' not in data:
            return jsonify({'error': 'No image data provided'}), 400

        # Remove data URL prefix if present
        image_data = data['image']
        if 'data:image' in image_data:
            image_data = image_data.split(',')[1]

        # Convert base64 to image
        image_bytes = base64.b64decode(image_data)
        image = Image.open(BytesIO(image_bytes))
        
        # Convert PIL Image to OpenCV format
        opencv_image = cv2.cvtColor(np.array(image), cv2.COLOR_RGB2BGR)

        # Process image
        faces = detect_faces(opencv_image)
        results = []

        for face_data in faces:
            face_img = face_data['face']
            embedding = extract_embedding(face_img)
            
            if embedding is not None:
                results.append({
                    'box': face_data['box'],
                    'embedding': embedding.tolist() if isinstance(embedding, np.ndarray) else embedding
                })

        return jsonify({
            'success': True,
            'faces': results
        })

    except Exception as e:
        return jsonify({'error': str(e)}), 500