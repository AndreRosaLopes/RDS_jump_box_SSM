locals {
  owner          = "TerraformUser"
  reference_date = "2025-10-25"
  project        = "aws_terraform_2025oct"
  region         = "us-east-2"
}

###################################
# Variables with values provided via .tfvars files:
###################################

variable "environment" {
  description = "The environment for the resources (e.g., dev, prod)."
  type        = string
}

variable "database_name" {
  description = "The name of the database to create when the DB instance is created."
  type        = string
}

variable "master_username" {
  description = "The name of master user for the client DB."
  type        = string
} 

variable "master_password" {
  description = "The password for the master database user."
  type        = string
  sensitive   = true
}

variable "instance_type_bastion" {
  description = "The instance type for the bastion host."
  type        = string
}