resource "aws_rds_cluster" "rds-cluster" {
  cluster_identifier = "rds-cluster"
  engine             = "aurora-postgresql"
  engine_mode        = "provisioned"
  engine_version     = "17.4"
  database_name      = var.database_name
  master_username    = var.master_username
  master_password    = var.master_password
  storage_encrypted  = true
  vpc_security_group_ids = [aws_security_group.sg-rds.id]
  db_subnet_group_name   = aws_db_subnet_group.subnet-group-rds.name
  skip_final_snapshot = true


  serverlessv2_scaling_configuration {
    max_capacity             = 1.0
    min_capacity             = 0.5
    seconds_until_auto_pause = 300
  }
}

resource "aws_rds_cluster_instance" "rds-cluster-instance" {
  cluster_identifier = aws_rds_cluster.rds-cluster.id
  instance_class     = "db.serverless"
  engine             = aws_rds_cluster.rds-cluster.engine
  engine_version     = aws_rds_cluster.rds-cluster.engine_version
}