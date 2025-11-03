resource "aws_vpc_endpoint" "ssm" {
  vpc_id       = aws_vpc.vpc.id
  service_name = "com.amazonaws.${local.region}.ssm"
  vpc_endpoint_type = "Interface"
  subnet_ids   = [aws_subnet.subnet-bastion.id]
  security_group_ids = [aws_security_group.sg-endpoints.id]

  private_dns_enabled = true
  tags = { Name = "ssm-endpoint-${var.environment}-${local.project}" }
}

resource "aws_vpc_endpoint" "ssmmessages" {
  vpc_id       = aws_vpc.vpc.id
  service_name = "com.amazonaws.${local.region}.ssmmessages"
  vpc_endpoint_type = "Interface"
  subnet_ids   = [aws_subnet.subnet-bastion.id]
  security_group_ids = [aws_security_group.sg-endpoints.id]

  private_dns_enabled = true
  tags = { Name = "ssmmessages-endpoint-${var.environment}-${local.project}" }
}

resource "aws_vpc_endpoint" "ec2messages" {
  vpc_id       = aws_vpc.vpc.id
  service_name = "com.amazonaws.${local.region}.ec2messages"
  vpc_endpoint_type = "Interface"
  subnet_ids   = [aws_subnet.subnet-bastion.id]
  security_group_ids = [aws_security_group.sg-endpoints.id]

  private_dns_enabled = true
  tags = { Name = "ec2messages-endpoint-${var.environment}-${local.project}" }
}

resource "aws_vpc_endpoint" "rds" {
  vpc_id             = aws_vpc.vpc.id
  service_name       = "com.amazonaws.${local.region}.rds"
  vpc_endpoint_type  = "Interface"
  subnet_ids         = [aws_subnet.subnet-bastion.id]
  security_group_ids = [aws_security_group.sg-endpoints.id]
  private_dns_enabled = true

  tags = { Name = "rds-endpoint-${var.environment}-${local.project}" }
}