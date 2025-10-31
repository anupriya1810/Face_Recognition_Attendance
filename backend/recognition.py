import cv2
import numpy as np
import face_recognition
from PIL import Image
import io
import base64

class FaceRecognition:
    _instance = None

    def __init__(self):
        self.known_face_encodings = []
        self.known_face_names = []
        self.face_locations = []
        self.face_encodings = []
        self.process_current_frame = True

    @classmethod
    def get_instance(cls):
        if cls._instance is None:
            cls._instance = cls()
        return cls._instance

    def add_face(self, image_data, student_id):
        """Add a new face to the recognition system"""
        # Convert base64 to image
        if isinstance(image_data, str) and image_data.startswith('data:image'):
            image_data = image_data.split(',')[1]
        
        image_bytes = base64.b64decode(image_data)
        image = Image.open(io.BytesIO(image_bytes))
        
        # Convert PIL Image to numpy array
        image_np = np.array(image)
        
        # Convert BGR to RGB
        if len(image_np.shape) == 3:
            image_np = cv2.cvtColor(image_np, cv2.COLOR_BGR2RGB)
        
        # Find face locations and encodings
        face_locations = face_recognition.face_locations(image_np)
        if not face_locations:
            return False, "No face detected in the image"
        
        face_encoding = face_recognition.face_encodings(image_np, face_locations)[0]
        
        # Add to known faces
        self.known_face_encodings.append(face_encoding)
        self.known_face_names.append(student_id)
        
        return True, "Face added successfully"

    def process_frame(self, frame_data):
        """Process a frame and return recognized faces"""
        # Convert base64 to image
        if isinstance(frame_data, str) and frame_data.startswith('data:image'):
            frame_data = frame_data.split(',')[1]
            
        image_bytes = base64.b64decode(frame_data)
        image = Image.open(io.BytesIO(image_bytes))
        
        # Convert PIL Image to numpy array
        frame = np.array(image)
        
        # Convert BGR to RGB
        if len(frame.shape) == 3:
            rgb_frame = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
        
        # Only process every other frame to save time
        if self.process_current_frame:
            # Find all faces in the current frame
            self.face_locations = face_recognition.face_locations(rgb_frame)
            self.face_encodings = face_recognition.face_encodings(rgb_frame, self.face_locations)
            
            face_names = []
            for face_encoding in self.face_encodings:
                # Check if the face matches any known face
                matches = face_recognition.compare_faces(self.known_face_encodings, face_encoding, tolerance=0.6)
                name = "Unknown"
                
                if True in matches:
                    first_match_index = matches.index(True)
                    name = self.known_face_names[first_match_index]
                
                face_names.append(name)
        
        self.process_current_frame = not self.process_current_frame
        
        # Return the results
        results = []
        for (top, right, bottom, left), name in zip(self.face_locations, face_names):
            results.append({
                'name': name,
                'location': {
                    'top': top,
                    'right': right,
                    'bottom': bottom,
                    'left': left
                }
            })
        
        return results

    def clear_faces(self):
        """Clear all known faces"""
        self.known_face_encodings = []
        self.known_face_names = []
        return True, "All faces cleared successfully"
