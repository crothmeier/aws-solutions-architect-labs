terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "${var.environment_name}-VPC"
    Lab  = "Lab06"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.environment_name}-IGW"
    Lab  = "Lab06"
  }
}

# Public Subnet 1
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_1_cidr
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.environment_name}-Public-Subnet-AZ1"
    Type = "Public"
    Lab  = "Lab06"
  }
}

# Public Subnet 2
resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_2_cidr
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.environment_name}-Public-Subnet-AZ2"
    Type = "Public"
    Lab  = "Lab06"
  }
}

# Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.environment_name}-Public-RT"
    Lab  = "Lab06"
  }
}

# Route Table Associations
resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

# Security Group for Web Servers
resource "aws_security_group" "web_server" {
  name        = "${var.environment_name}-WebServer-SG"
  description = "Security group for web servers with HTTP and SSH access"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH from anywhere (restrict in production)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.environment_name}-WebServer-SG"
    Lab  = "Lab06"
  }
}

# IAM Role for EC2
resource "aws_iam_role" "ec2_role" {
  name = "${var.environment_name}-EC2-Role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy",
    "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  ]

  tags = {
    Name = "${var.environment_name}-EC2-Role"
    Lab  = "Lab06"
  }
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.environment_name}-EC2-Profile"
  role = aws_iam_role.ec2_role.name
}

# Launch Template
resource "aws_launch_template" "web_server" {
  name_prefix   = "${var.environment_name}-LaunchTemplate-"
  image_id      = data.aws_ami.amazon_linux_2023.id
  instance_type = var.instance_type
  key_name      = var.key_name != "" ? var.key_name : null

  iam_instance_profile {
    arn = aws_iam_instance_profile.ec2_profile.arn
  }

  vpc_security_group_ids = [aws_security_group.web_server.id]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    set -e

    # Update system
    dnf update -y

    # Install Apache web server
    dnf install -y httpd

    # Install stress-ng for load testing
    dnf install -y stress-ng

    # Get instance metadata
    INSTANCE_ID=$(ec2-metadata --instance-id | cut -d " " -f 2)
    AVAILABILITY_ZONE=$(ec2-metadata --availability-zone | cut -d " " -f 2)
    INSTANCE_TYPE=$(ec2-metadata --instance-type | cut -d " " -f 2)
    LOCAL_IP=$(ec2-metadata --local-ipv4 | cut -d " " -f 2)
    PUBLIC_IP=$(ec2-metadata --public-ipv4 | cut -d " " -f 2)

    # Create a simple web page
    cat > /var/www/html/index.html <<HTML
    <!DOCTYPE html>
    <html>
    <head>
        <title>Lab 06 - Auto Scaling</title>
        <style>
            body {
                font-family: Arial, sans-serif;
                margin: 40px;
                background-color: #f0f0f0;
            }
            .container {
                background-color: white;
                padding: 20px;
                border-radius: 8px;
                box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            }
            h1 { color: #232f3e; }
            .info { margin: 10px 0; }
            .label { font-weight: bold; color: #666; }
            .value { color: #232f3e; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>Lab 06: EC2 Auto Scaling (Terraform)</h1>
            <div class="info">
                <span class="label">Instance ID:</span>
                <span class="value">$INSTANCE_ID</span>
            </div>
            <div class="info">
                <span class="label">Instance Type:</span>
                <span class="value">$INSTANCE_TYPE</span>
            </div>
            <div class="info">
                <span class="label">Availability Zone:</span>
                <span class="value">$AVAILABILITY_ZONE</span>
            </div>
            <div class="info">
                <span class="label">Private IP:</span>
                <span class="value">$LOCAL_IP</span>
            </div>
            <div class="info">
                <span class="label">Public IP:</span>
                <span class="value">$PUBLIC_IP</span>
            </div>
            <hr>
            <p>This instance was launched by Auto Scaling Group</p>
            <p>To test scaling: SSH into this instance and run: <code>stress-ng --cpu 2 --timeout 300s</code></p>
        </div>
    </body>
    </html>
    HTML

    # Start and enable Apache
    systemctl start httpd
    systemctl enable httpd

    # Create a status file
    echo "User Data execution completed at $(date)" > /var/log/userdata-status.log
  EOF
  )

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.environment_name}-ASG-Instance"
      Lab  = "Lab06"
    }
  }

  tags = {
    Name = "${var.environment_name}-LaunchTemplate"
    Lab  = "Lab06"
  }
}

# Auto Scaling Group
resource "aws_autoscaling_group" "web_server" {
  name                = "${var.environment_name}-ASG"
  vpc_zone_identifier = [aws_subnet.public_1.id, aws_subnet.public_2.id]
  min_size            = var.min_size
  max_size            = var.max_size
  desired_capacity    = var.desired_capacity
  health_check_type   = "EC2"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.web_server.id
    version = "$Latest"
  }

  enabled_metrics = [
    "GroupInServiceInstances",
    "GroupTotalInstances",
    "GroupDesiredCapacity",
    "GroupMinSize",
    "GroupMaxSize"
  ]

  tag {
    key                 = "Name"
    value               = "${var.environment_name}-ASG-Instance"
    propagate_at_launch = true
  }

  tag {
    key                 = "Lab"
    value               = "Lab06"
    propagate_at_launch = true
  }
}

# Auto Scaling Policy - Target Tracking
resource "aws_autoscaling_policy" "target_tracking" {
  name                   = "${var.environment_name}-TargetTracking-Policy"
  autoscaling_group_name = aws_autoscaling_group.web_server.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 50.0
  }
}

# CloudWatch Alarm - High CPU (for visibility)
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "${var.environment_name}-High-CPU"
  alarm_description   = "Trigger when CPU exceeds threshold"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = var.scale_out_threshold

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.web_server.name
  }

  tags = {
    Name = "${var.environment_name}-High-CPU-Alarm"
    Lab  = "Lab06"
  }
}

# CloudWatch Alarm - Low CPU (for visibility)
resource "aws_cloudwatch_metric_alarm" "low_cpu" {
  alarm_name          = "${var.environment_name}-Low-CPU"
  alarm_description   = "Trigger when CPU falls below threshold"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = var.scale_in_threshold

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.web_server.name
  }

  tags = {
    Name = "${var.environment_name}-Low-CPU-Alarm"
    Lab  = "Lab06"
  }
}
