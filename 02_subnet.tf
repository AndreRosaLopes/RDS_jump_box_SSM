# RDS Subnet Group
resource "aws_db_subnet_group" "subnet-group-rds" {
  name       = "rds-subnet-group-${var.environment}-${local.project}"
  subnet_ids = [aws_subnet.subnet-RDS-A.id, aws_subnet.subnet-RDS-B.id]

  tags = {
    Name = "rds-subnet-group-${var.environment}-${local.project}"
  }
}


# RDS Subnet - Availability Zone A
resource "aws_subnet" "subnet-RDS-A" {
  cidr_block        = cidrsubnet(aws_vpc.vpc.cidr_block, 2, 1)
  vpc_id            = aws_vpc.vpc.id
  availability_zone = "${local.region}a"
  map_public_ip_on_launch = false

  tags = {
    Name = "subnet-RDS-A-${var.environment}-${local.project}"
  }
}

# RDS Subnet - Availability Zone B
resource "aws_subnet" "subnet-RDS-B" {
  cidr_block        = cidrsubnet(aws_vpc.vpc.cidr_block, 2, 2)
  vpc_id            = aws_vpc.vpc.id
  availability_zone = "${local.region}b"
  map_public_ip_on_launch = false

  tags = {
    Name = "subnet-RDS-B-${var.environment}-${local.project}"
  }
}

# -----------------------------

# Bastion Subnet
resource "aws_subnet" "subnet-bastion" {
  cidr_block        = cidrsubnet(aws_vpc.vpc.cidr_block, 2, 0)
  vpc_id            = aws_vpc.vpc.id
  availability_zone = "${local.region}a"
  map_public_ip_on_launch = false

  tags = {
    Name = "subnet-bastion-${var.environment}-${local.project}"
  }
}