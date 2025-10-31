#!/bin/bash

# Get the security group ID associated with your EC2 instance
SECURITY_GROUP_ID=$(aws ec2 describe-instances \
    --instance-ids $(curl -s http://169.254.169.254/latest/meta-data/instance-id) \
    --query 'Reservations[0].Instances[0].SecurityGroups[0].GroupId' \
    --output text)

# Allow inbound traffic for backend API (port 5000)
aws ec2 authorize-security-group-ingress \
    --group-id $SECURITY_GROUP_ID \
    --protocol tcp \
    --port 5000 \
    --cidr 0.0.0.0/0

# Allow inbound traffic for frontend (port 3000)
aws ec2 authorize-security-group-ingress \
    --group-id $SECURITY_GROUP_ID \
    --protocol tcp \
    --port 3000 \
    --cidr 0.0.0.0/0

# Allow inbound traffic for frontend (port 3001)
aws ec2 authorize-security-group-ingress \
    --group-id $SECURITY_GROUP_ID \
    --protocol tcp \
    --port 3001 \
    --cidr 0.0.0.0/0

echo "Security group rules have been updated successfully!"