output "bastion_instance_id" {
  value = aws_instance.bastion_instance.id
}

output "rds_cluster_endpoint" {
  value = aws_rds_cluster.rds-cluster.endpoint
}



# Create params.json file for SSM port forwarding
resource "local_file" "params_file" {
  content = jsonencode({
    host            = [aws_rds_cluster.rds-cluster.endpoint]
    portNumber      = ["5432"]
    localPortNumber = ["15432"]
  })
  filename = "${path.module}/params.json"
}

output "instructions" {
  value = "To connect to the RDS instance via the bastion host, run the following command:\n\naws ssm start-session --target ${aws_instance.bastion_instance.id} --document-name AWS-StartPortForwardingSessionToRemoteHost --parameters file://params.json"
}