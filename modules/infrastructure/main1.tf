#vpc

resource "aws_vpc" "main_vpc" {
  cidr_block = var.vpc_cidr

  tags = {
    Name = "project-vpc"
  }
}

#subnets

resource "aws_subnet" "subnet1" {
  vpc_id            = aws_vpc.main_vpc.id
  cidr_block        = var.subnet1_cidr
  availability_zone = var.az1
}

resource "aws_subnet" "subnet2" {
  vpc_id            = aws_vpc.main_vpc.id
  cidr_block        = var.subnet2_cidr
  availability_zone = var.az2
}

#security group

resource "aws_security_group" "web_sg" {
  vpc_id = aws_vpc.main_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
#Ec2

resource "aws_instance" "web" {
  ami           = var.ami
  instance_type = "t3.micro"
  subnet_id     = aws_subnet.subnet1.id
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  #iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  tags = {
    Name = "web-server"
  }
}

#load balancer

resource "aws_lb" "app_lb" {
  name               = "project-alb"
  load_balancer_type = "application"
  subnets = [
    aws_subnet.subnet1.id,
    aws_subnet.subnet2.id
  ]
}

#s3

resource "aws_s3_bucket" "bucket" {
  bucket = var.bucket_name
}

#internet gateway

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main_vpc.id
}

#route table
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

#route table association

resource "aws_route_table_association" "rta1" {
  subnet_id      = aws_subnet.subnet1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "rta2" {
  subnet_id      = aws_subnet.subnet2.id
  route_table_id = aws_route_table.public_rt.id
}

#IAM role+policy
#resource "aws_iam_role" "ec2_role" {
 # name = "ec2-role"

  #assume_role_policy = jsonencode({
   # Version = "2012-10-17"
    #Statement = [{
      #Effect = "Allow"
      #Principal = {
       # Service = "ec2.amazonaws.com"
      #}
      #Action = "sts:AssumeRole"
    #}]
  #})
#}

#resource "aws_iam_role_policy_attachment" "s3_access" {
 # role       = aws_iam_role.ec2_role.name
  #policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
#}

#instance profile
#resource "aws_iam_instance_profile" "ec2_profile" {
 # name = "ec2-profile"
  #role = aws_iam_role.ec2_role.name
#}

#


#cloud watch log
resource "aws_cloudwatch_log_group" "app_logs" {
  name              = "/project/app-logs"
  retention_in_days = 7
}

#alarm
resource "aws_cloudwatch_metric_alarm" "cpu_alarm" {
  alarm_name          = "high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 70
}

#Launch template

resource "aws_launch_template" "web_template" {
  name_prefix   = "web-template"
  image_id      = var.ami
  instance_type = "t3.micro"

  vpc_security_group_ids = [aws_security_group.web_sg.id]
}

#Auto scaling group
resource "aws_autoscaling_group" "web_asg" {

  desired_capacity = 2
  max_size         = 3
  min_size         = 1

  vpc_zone_identifier = [
    aws_subnet.subnet1.id,
    aws_subnet.subnet2.id
  ]

  launch_template {
    id      = aws_launch_template.web_template.id
    version = "$Latest"
  }
}


