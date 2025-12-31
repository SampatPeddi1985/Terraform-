resource "aws_key_pair" "my_key" {
  key_name   = "terr_key_ec2.pub"
  public_key = file("terra_key_ec2.pub")
}

resource "aws_default_vpc" "default" {}

resource "aws_security_group" "my_sg" {
  name        = "automate_sg"
  vpc_id      = aws_default_vpc.default.id
  description = "my_sg"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "ssh_open"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "http_open"
  }

  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "flaskapp_open"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "open_all"
  }

  tags = {
    description = "myec2"
  }
}

resource "aws_instance" "my_instance" {
  ami           = var.ec2_ami_id
  instance_type = var.ec2_instance_type
  user_data = file("install_nginx.sh")

  key_name = aws_key_pair.my_key.key_name

  # ✅ FIXED reference
  vpc_security_group_ids = [aws_security_group.my_sg.id]

  root_block_device {
    volume_size = var.ec2_root_storage_size 
    volume_type = "gp3"
  }

  tags = {
    Name = "my_instance"
  }
}

