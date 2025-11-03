resource "aws_instance" "bastion_instance" {

  ami                         = "ami-07b081668df18b135" # Amazon Linux 2 AMI (HVM), SSD Volume Type
  instance_type               = var.instance_type_bastion
  iam_instance_profile        = aws_iam_instance_profile.ec2_ssm_instance_profile.name
  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.sg-bastion.id]
  subnet_id                  = aws_subnet.subnet-bastion.id
  tags = {
    Name = "BastionInstance-${var.environment}-${local.project}"
  }
}