#!/bin/bash

# EC2 instance details
EC2_HOST="ec2-13-60-89-77.eu-north-1.compute.amazonaws.com"
KEY_PATH="C:/Users/vijay/recognition.pem"  # Updated key path

echo "Starting deployment to EC2 instance..."

# Copy setup scripts to EC2
scp -i "$KEY_PATH" setup_ec2.sh run_app.sh configure_security_groups.sh ec2-user@$EC2_HOST:~

# SSH into EC2 and execute setup
ssh -i "$KEY_PATH" ec2-user@$EC2_HOST << 'EOF'
    # Make scripts executable
    chmod +x setup_ec2.sh run_app.sh configure_security_groups.sh

    # Configure security groups
    ./configure_security_groups.sh

    # Run setup script
    ./setup_ec2.sh

    # Clone the repository
    cd /home/ec2-user/face-recognition-attendance
    git clone https://github.com/anupriya1810/Face_Recognition_Attendance.git .

    # Install dependencies and start the application
    ./run_app.sh
EOF

echo "Deployment completed! The application should now be running on your EC2 instance."
echo "Frontend: http://$EC2_HOST:3001"
echo "Backend: http://$EC2_HOST:5000"