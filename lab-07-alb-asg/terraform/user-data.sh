#!/bin/bash
set -e

# Update system
dnf update -y

# Install Apache and stress tool
dnf install -y httpd stress-ng

# Get instance metadata
INSTANCE_ID=$(ec2-metadata --instance-id | cut -d " " -f 2)
AVAILABILITY_ZONE=$(ec2-metadata --availability-zone | cut -d " " -f 2)
INSTANCE_TYPE=$(ec2-metadata --instance-type | cut -d " " -f 2)
LOCAL_IP=$(ec2-metadata --local-ipv4 | cut -d " " -f 2)

# Create web page
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>Lab 07 - ALB with Auto Scaling</title>
    <meta http-equiv="refresh" content="5">
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 40px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
        }
        .container {
            background-color: rgba(255,255,255,0.1);
            padding: 30px;
            border-radius: 10px;
            backdrop-filter: blur(10px);
        }
        h1 { color: white; }
        .info { margin: 15px 0; font-size: 18px; }
        .label { font-weight: bold; }
        .badge {
            background: rgba(255,255,255,0.2);
            padding: 5px 10px;
            border-radius: 5px;
            display: inline-block;
            margin: 5px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎯 Lab 07: Application Load Balancer (Terraform)</h1>
        <hr>
        <div class="info">
            <span class="label">Instance ID:</span>
            <span class="badge">$INSTANCE_ID</span>
        </div>
        <div class="info">
            <span class="label">Instance Type:</span>
            <span class="badge">$INSTANCE_TYPE</span>
        </div>
        <div class="info">
            <span class="label">Availability Zone:</span>
            <span class="badge">$AVAILABILITY_ZONE</span>
        </div>
        <div class="info">
            <span class="label">Private IP:</span>
            <span class="badge">$LOCAL_IP</span>
        </div>
        <hr>
        <p>✅ Health check endpoint: Active</p>
        <p>🔄 Page auto-refreshes every 5 seconds</p>
        <p>📊 Behind Application Load Balancer</p>
    </div>
</body>
</html>
EOF

# Start Apache
systemctl start httpd
systemctl enable httpd
