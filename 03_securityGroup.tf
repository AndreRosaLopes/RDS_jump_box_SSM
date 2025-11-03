##########################################################
# Security Group for Bastion Host
#
# VPC: "vpc"
# └── Security Group: "sg-bastion"
#     ├── Egress: tcp/443  → AWS services and SSM Endpoints
#     ├── Egress: tcp/5432 → "sg-rds"
#     └── Ingress: tcp/443 ← RDS
#
##########################################################

resource "aws_security_group" "sg-bastion" {
  name        = "bastion-sg-${var.environment}-${local.project}"
  description = "Security group for bastion host"
  vpc_id      = aws_vpc.vpc.id
}

# Allow outbound communication through SSM / https (port 443)
resource "aws_vpc_security_group_egress_rule" "bastion-egress-ssm" {
  security_group_id = aws_security_group.sg-bastion.id
  cidr_ipv4         = "0.0.0.0/0"     # → AWS Services
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}
# RDS port forwarding
resource "aws_vpc_security_group_egress_rule" "bastion-egress-rds" {
  security_group_id              = aws_security_group.sg-bastion.id
  referenced_security_group_id   = aws_security_group.sg-rds.id
  ip_protocol                    = "tcp"
  from_port                      = 5432
  to_port                        = 5432
}

resource "aws_vpc_security_group_ingress_rule" "bastion-ingress-rds" {
  security_group_id = aws_security_group.sg-bastion.id
  referenced_security_group_id = aws_security_group.sg-rds.id
  from_port         = 5432
  to_port           = 5432
  ip_protocol       = "tcp"
  
}

# -------------------------------------------

##########################################################
# Security Group for Endpoints
#
# VPC: "vpc"
# └── Security Group: "sg-endpoints" (HTTPS)
#     ├── Egress: tcp/443  → AWS Services
#     └── Ingress: tcp/443 ← "sg-bastion"
#
##########################################################

resource "aws_security_group" "sg-endpoints" {
  name   = "endpoints-sg-${var.environment}-${local.project}"
  vpc_id = aws_vpc.vpc.id
}

# Allow Egress to AWS Services (SSM, SSM Messages, EC2 Messages)
resource "aws_vpc_security_group_egress_rule" "endpoints-to-ssm" {
  security_group_id = aws_security_group.sg-endpoints.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

# The SSM Agent connects to Session Manager over TCP 443. Allow inbound HTTPS from the EC2 instance (bastion host)
resource "aws_vpc_security_group_ingress_rule" "bastion-to-endpoints" {
  security_group_id            = aws_security_group.sg-endpoints.id
  referenced_security_group_id = aws_security_group.sg-bastion.id
  from_port                    = 443
  to_port                      = 443
  ip_protocol                  = "tcp"
}


##########################################################
# Security Group for RDS
#
# VPC: "vpc"
# └── Security Group: "sg-rds"
#     ├── Egress: tcp/443   → AWS services (0.0.0.0/0)  ** está com todas as portas... não está no terraform!!!
#     ├── Egress: tcp/5432  → "sg-bastion" *** não implementado!!!
#     └── Ingress: tcp/5432 ← "sg-bastion"
#         * Attached to: RDS "rds-cluster"
#
##########################################################

resource "aws_security_group" "sg-rds" {
  name        = "rds-sg-${var.environment}-${local.project}"
  description = "Security group for RDS"
  vpc_id      = aws_vpc.vpc.id
}

resource "aws_vpc_security_group_egress_rule" "rds-to-AWSservices-bastion" {
  security_group_id = aws_security_group.sg-rds.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

resource "aws_vpc_security_group_egress_rule" "rds-to-bastion" {
  security_group_id = aws_security_group.sg-rds.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 5432
  to_port           = 5432
}


# Allow inbound traffic from Bastion to RDS
resource "aws_vpc_security_group_ingress_rule" "bastion-to-rds" {
  security_group_id = aws_security_group.sg-rds.id
  referenced_security_group_id = aws_security_group.sg-bastion.id
  from_port         = 5432
  to_port           = 5432
  ip_protocol       = "tcp"
}


