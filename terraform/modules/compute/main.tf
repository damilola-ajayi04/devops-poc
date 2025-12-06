# AMI (Amazon Linux 2 - safe, common)
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Application EC2 (CDE - Private)
resource "aws_instance" "app" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = element(var.private_subnets, 0)
  vpc_security_group_ids      = [var.app_security_group_id]
  associate_public_ip_address = false

  tags = {
    Name = "app-instance"
    Role = "application"
  }
}
# Database EC2 (CDE - Private)
resource "aws_instance" "db" {
  ami                         = data.aws_ami.amazon_linux.id
  instance_type               = "t3.micro"
  subnet_id                   = element(var.private_subnets, 1)
  vpc_security_group_ids      = [var.db_security_group_id]
  associate_public_ip_address = false

  tags = {
    Name = "db-instance"
    Role = "database"
  }
}
