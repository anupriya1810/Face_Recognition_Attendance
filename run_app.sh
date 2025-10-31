#!/bin/bash

# Activate virtual environment
source /home/ubuntu/face-recognition-app/venv/bin/activate

# Start backend server with PM2
cd /home/ubuntu/face-recognition-app/backend
pm2 start "python app.py" --name "face-recognition-backend"

# Start frontend server with PM2
cd /home/ubuntu/face-recognition-app/frontend
pm2 start "npm run start" --name "face-recognition-frontend"

echo "Application started successfully!"