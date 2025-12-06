# ALB Security Group (DMZ)
resource "aws_security_group" "alb_sg" {
  name        = "alb-sg"
  description = "Allow HTTPS from the Internet"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTPS from Internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Forward traffic to app layer"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = { Name = "alb-sg" }
}

# App Security Group (CDE)
resource "aws_security_group" "app_sg" {
  name        = "app-sg"
  description = "Application security group (CDE)"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Traffic only from ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    description = "Restricted outbound"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "app-sg" }
}

# Database Security Group (CDE)
resource "aws_security_group" "db_sg" {
  name        = "db-sg"
  description = "Database security group (CDE)"
  vpc_id      = var.vpc_id

  ingress {
    description     = "MySQL from App only"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
  }

  egress {
    description = "Internal traffic only"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [var.vpc_cidr]
  }

  tags = { Name = "db-sg" }
}
