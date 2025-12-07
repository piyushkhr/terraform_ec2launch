provider "aws" {
  region = "ap-south-1"  #Tells terraform to use the Mumbai region ( can add region code to it )
}

resource "aws_instance" "mywebserver1" {   #creates one EC2 instance; webserver is the resource name used in Terraform.
  ami           = "ami-0f5ee92e2d63afc18"  # Amazon Linux 2023 kernel-6.1  AMI (Mumbai)
  instance_type = "t3.micro"        #the hardware profile.
  key_name      = "piyush-key"             # <-- your key name (without .pem)

  security_groups = [aws_security_group.web_sg.name]

  user_data = <<-EOF
#!/bin/bash
#!/bin/bash
apt update -y
apt install -y apache2

systemctl start apache2
systemctl enable apache2

cat <<EOF > /var/www/html/index.html
<html>
  <head>
    <title>Terraform Web Server</title>
  </head>
  <body style="font-family: Arial; text-align: center; margin-top: 50px;">
    <h1>Welcome to My Website Deployed with Terraform!</h1>
    <h2>Instance: $(hostname -f)</h2>
    <p>This page is running on an Apache server installed via User Data.</p>
  </body>
</html>
EOF


  tags = {
    Name = "Terraform-WebServer"
  }
}

resource "aws_security_group" "web_sg" {
  name        = "terraform-web-sg"
  description = "Allow HTTP and SSH"

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "terraform-sg"
  }
}
