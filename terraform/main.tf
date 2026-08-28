terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"  # FIXED: was =>4.0
    }
  }
  backend "s3" {}
}

provider "aws" {
  region = var.region
}

variable "region" {}
variable "public_key" {}
variable "private_key" {}
variable "key_name" {}

resource "aws_key_pair" "deployer" {
  key_name   = var.key_name
  public_key = var.public_key
}

resource "aws_security_group" "server_sg" {
  name = "rubiccon-sg"
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "ec2_role" {
  name = "ec2-ecr-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ecr" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_instance_profile" "ec2-profile" {  # FIXED: was (
  name = "ec2-profile"
  role = aws_iam_role.ec2_role.name
}

resource "aws_instance" "server" {  # This name must match outputs.tf
  ami                    = "ami-0c02fb55956c7d316" # Ubuntu 22.04 us-east-1
  instance_type          = "t2.micro"
  key_name               = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.server_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2-profile.name

  tags = {
    Name = "rubiccon-server"
  }
}