# EC2 instance details
$EC2_HOST = "ec2-13-60-89-77.eu-north-1.compute.amazonaws.com"
$KEY_PATH = "C:\Users\vijay\recognition.pem"

Write-Host "Starting deployment to EC2 instance..."

# Copy setup scripts to EC2
Write-Host "Copying setup scripts..."
scp -i $KEY_PATH setup_ec2.sh run_app.sh configure_security_groups.sh ubuntu@${EC2_HOST}:~

# Create and execute remote script
$remoteScript = @'
#!/bin/bash
cd ~

# Make scripts executable
chmod +x setup_ec2.sh run_app.sh configure_security_groups.sh

# Configure security groups
./configure_security_groups.sh

# Run setup script
./setup_ec2.sh

# Create application directory
mkdir -p /home/ubuntu/face-recognition-attendance

# Clone the repository
cd /home/ubuntu/face-recognition-attendance
git clone https://github.com/anupriya1810/Face_Recognition_Attendance.git .

# Install dependencies and start the application
./run_app.sh
'@

# Save remote script to a temporary file
$tempFile = New-TemporaryFile
$remoteScript | Out-File -FilePath $tempFile -Encoding ASCII

# Copy and execute remote script
Write-Host "Copying and executing remote script..."
scp -i $KEY_PATH $tempFile ubuntu@${EC2_HOST}:~/deploy.sh
ssh -i $KEY_PATH ubuntu@${EC2_HOST} "chmod +x ~/deploy.sh && ~/deploy.sh"

# Clean up temporary file
Remove-Item $tempFile

Write-Host "Deployment completed! The application should now be running on your EC2 instance."
Write-Host "Frontend: http://$EC2_HOST:3001"
Write-Host "Backend: http://$EC2_HOST:5000"