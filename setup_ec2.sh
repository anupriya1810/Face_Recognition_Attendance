#!/bin/bash

echo "Starting setup..."

# Update package list
sudo apt-get update

# Install Node.js 18.x
if ! command -v node &> /dev/null; then
    curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
    sudo apt-get install -y nodejs
fi

# Install required system dependencies for OpenCV and face_recognition
sudo apt-get install -y \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libglib2.0-0 \
    libgl1-mesa-glx \
    cmake \
    python3-dev \
    python3-pip \
    python3-venv

# Install PM2 globally
npm install -g pm2

# Create virtual environment
python3 -m venv /home/ubuntu/face-recognition-attendance/venv

echo "Setup completed successfully!"