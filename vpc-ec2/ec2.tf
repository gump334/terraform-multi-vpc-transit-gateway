# Data source to get the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# User data script to install and configure Apache web server
locals {
  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    
    # Get instance metadata
    INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
    AZ=$(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)
    PRIVATE_IP=$(curl -s http://169.254.169.254/latest/meta-data/local-ipv4)
    
    # Create a simple web page
    cat <<HTML > /var/www/html/index.html
    <!DOCTYPE html>
    <html>
    <head>
        <title>Web Server - VPC Demo</title>
        <style>
            body { font-family: Arial, sans-serif; margin: 40px; background-color: #f0f0f0; }
            .container { background-color: white; padding: 20px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
            .header { color: #333; border-bottom: 2px solid #007bff; padding-bottom: 10px; }
            .info { margin: 20px 0; }
            .label { font-weight: bold; color: #007bff; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1 class="header">🌐 Multi-VPC Web Server</h1>
            <div class="info">
                <p><span class="label">Instance ID:</span> $INSTANCE_ID</p>
                <p><span class="label">Availability Zone:</span> $AZ</p>
                <p><span class="label">Private IP:</span> $PRIVATE_IP</p>
                <p><span class="label">Server Time:</span> $(date)</p>
            </div>
            <p>✅ This web server is running in a private subnet and connected via Transit Gateway!</p>
            <p>🏓 Ping functionality is enabled for connectivity testing.</p>
        </div>
    </body>
    </html>
HTML
    
    # Enable ping responses
    echo 0 > /proc/sys/net/ipv4/icmp_echo_ignore_all
    echo "net.ipv4.icmp_echo_ignore_all = 0" >> /etc/sysctl.conf
    
    # Start and enable Apache
    systemctl restart httpd
    systemctl status httpd
  EOF
  )
}

# Create EC2 instances in private subnets
resource "aws_instance" "web_server" {
  count = var.vpc_count

  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name              = var.key_pair_name
  subnet_id             = aws_subnet.private[count.index].id
  vpc_security_group_ids = [aws_security_group.web_server[count.index].id]

  user_data = local.user_data

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-web-server"
    VPC  = var.vpc_names[count.index]
    Type = "WebServer"
  })

  # Ensure the instance is replaced if user data changes
  user_data_replace_on_change = true
}

# Optional: Create bastion hosts in public subnets for SSH access
resource "aws_instance" "bastion" {
  count = var.vpc_count

  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  key_name              = var.key_pair_name
  subnet_id             = aws_subnet.public[count.index].id
  vpc_security_group_ids = [aws_security_group.bastion[count.index].id]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y htop tree
    
    # Enable ping responses
    echo 0 > /proc/sys/net/ipv4/icmp_echo_ignore_all
    echo "net.ipv4.icmp_echo_ignore_all = 0" >> /etc/sysctl.conf
  EOF
  )

  tags = merge(local.common_tags, {
    Name = "${var.vpc_names[count.index]}-bastion"
    VPC  = var.vpc_names[count.index]
    Type = "Bastion"
  })
}