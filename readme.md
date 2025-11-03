# SSH-Free Secure Access to RDS Using Systems Manager and Bastion Host Port Forwarding (AWS + Terraform)

## Introduction

A bastion host (or jump box) is a hardened server that acts as a single controlled entry point to resources within a private network. Traditionally, SSH tunnels (port 22) are used to access private instances through the bastion, which requires exposing the SSH port to the internet and managing key pairs.

In this project, we implement a secure and fully managed connection to an AWS RDS (Serverless) database using AWS Systems Manager (SSM) Port Forwarding, without opening port 22 or attaching an Internet Gateway.

This approach provides:

* Enhanced security: no inbound ports are exposed to the internet.
* Simplified access management: authentication and authorization are handled through IAM, not SSH keys.
* Private-only architecture: all resources, including the bastion host and RDS, remain in private subnets.
* Auditable sessions: connections are logged and monitored via AWS CloudTrail and SSM Session Manager.

| Item             | Traditional SSH Bastion        | Bastion via SSM Port Forwarding |
| ---------------- | ------------------------------ | ------------------------------- |
| Port opening     | Requires 22/TCP exposed in VPC | No inbound ports opened         |
| Authentication   | SSH keys                       | IAM (user or role)              |
| Session auditing | Manual, limited logs           | CloudTrail + SSM Session logs   |
| Connectivity     | Direct (you → bastion)         | Routed via SSM service          |
| Tunnel           | Created via local SSH          | Created via SSM Agent and CLI   |

The result is a modern, secure, and compliant way to connect to RDS databases in isolated VPC environments—ideal for production workloads.

## Objective

The goal of this project is to **deploy a secure AWS RDS instance with a bastion host** using **Terraform**. The connection to the RDS is handled via **SSM Port Forwarding**, ensuring:

* No SSH port (22) is exposed.
* All resources remain in private subnets.
* Access is fully auditable and managed via IAM roles.

---

## Architecture

```yaml
VPC: "vpc" (10.0.0.0/20)
├── DB Subnet Group:
│   ├── Subnet: "subnet-RDS-A" (10.0.4.0/22)
│   ├── Subnet: "subnet-RDS-B" (10.0.8.0/22)
│   └── RDS: "rds-cluster"
│       └── Security Group: "sg-rds"
│
├── Subnet: "subnet-bastion" (10.0.0.0/22)
│   ├── EC2: "bastion_instance"
│   │   ├── Security Group: "sg-bastion"
│   │   └── IAM Role: AmazonSSMManagedInstanceCore
│   │
│   ├── VPC Endpoint: com.amazonaws.<region>.ssm
│   ├── VPC Endpoint: com.amazonaws.<region>.ssmmessages
│   ├── VPC Endpoint: com.amazonaws.<region>.ec2messages
│   └── VPC Endpoint: com.amazonaws.<region>.rds
│       └── All VPC Endpoints with Security Group: "sg-endpoints"
│
├── Security Group: "sg-bastion"
│   ├── Egress: tcp/443  → AWS services and SSM Endpoints
│   ├── Egress: tcp/5432 → "sg-rds"
│   └── Ingress: tcp/443 ← RDS
│       * Attached to: EC2 "bastion_instance"
│
├── Security Group: "sg-endpoints" (HTTPS)
│   ├── Egress: tcp/443  → AWS Services
│   └── Ingress: tcp/443 ← "sg-bastion"
│       * Attached to: VPC Endpoint com.amazonaws.<region>.ssm
│       * Attached to: VPC Endpoint com.amazonaws.<region>.ssmmessages
│       * Attached to: VPC Endpoint com.amazonaws.<region>.ec2messages
│
└── Security Group: "sg-rds"
    ├── Egress: tcp/443   → AWS services
    ├── Egress: tcp/5432  → "sg-bastion"
    └── Ingress: tcp/5432 ← "sg-bastion"
        * Attached to: RDS "rds-cluster"
```

<img src="figures/architeture.png" width=98% />

## EC2 bastion host

### Choosing the AMI

The goal is to use an AMI that comes with the latest SSM Agent pre-installed for easier management. I have choosed the last AMI Amazon Linux 2 for EC2 bastion host, `ami-07b081668df18b135`:
```
aws ssm get-parameter --name /aws/service/ami-amazon-linux-latest/amzn2-ami-hvm-x86_64-gp2
```

### Verifying with SSM agent is running

You can verify the status of the instance in `Systems Manager > Fleet Manager > Managed nodes`. If your bastion host appears there, it is correctly configured.

Alternatively, you can connect via the AWS Console using Session Manager:

<img src="figures/image.png" width=98% />

## Connecting to AWS postgres remotly

### Prerequisites

Before deploying this project, make sure the following tools are installed and properly configured on your local machine:
* Git
* AWS CLI
* Session Manager Plugin
* AWS Account
* pgAdmin (optional)

The user or role running Terraform must have permissions for `ec2:*`, `ssm:*`, `rds:*`, and `iam:*` (or use an admin profile in a non-production environment).

### Establishing the connection with EC2
For the development environment:
```
terraform apply
```
For the production environment:
```
terraform apply -var-file="prod.tfvars"  
```


After Terraform finishes, follow the instructions displayed in the command line. Copy and paste the command shown. Example:
```
aws ssm start-session --target i-0c9fea5871f80e031 --document-name AWS-StartPortForwardingSessionToRemoteHost --parameters file://params.json
```
You should see output similar to:
```ps
PS C:\Projetos\Terraform\RDS_Jump_Box> aws ssm start-session --target i-0ce46882bb0671aa4 --document-name AWS-StartPortForwardingSessionToRemoteHost --parameters file://params.json

Starting session with SessionId: terraform-use-XXXXXXXXXXXXXXXXXXXXXXXXXX
Port 15432 opened for sessionId terraform-use-XXXXXXXXXXXXXXXXXXXXXXXXXX.
Waiting for connections...

```

### Connecting to RDS

Configure pgAdmin (or another Postgres client) with the following parameters:

| Parameter             | Value       |
| --------------------- | ----------- |
| **Host name/address** | `127.0.0.1` |
| **Port**              | `15432`     |
| **Username**          | `admin123`  |
| **Password**          | `admin123`  |
| **Database**          | `test`      |


### Using database

You can now use the Postgres database freely. For demonstration purposes, you can use the example script `sql_script`.

<img src="figures/image-1.png" width=98% />

# Keys references

The following official references were essential for understanding and building this project:

* [Bastion host using SSM](https://docs.aws.amazon.com/prescriptive-guidance/latest/patterns/access-a-bastion-host-by-using-session-manager-and-amazon-ec2-instance-connect.html)
* [Automated configuration of Session Manager without an internet gateway](https://aws.amazon.com/pt/blogs/mt/automated-configuration-of-session-manager-without-an-internet-gateway/)
* [Install Session Manager plugin on Windows](https://docs.aws.amazon.com/systems-manager/latest/userguide/install-plugin-windows.html)
* [EC2 with SSM Agent preinstalled](https://docs.aws.amazon.com/systems-manager/latest/userguide/ami-preinstalled-agent.html)
* [Policies](https://docs.aws.amazon.com/service-authorization/latest/reference/reference_policies_actions-resources-contextkeys.html)
* [Bastion host](https://docs.aws.amazon.com/prescriptive-guidance/latest/patterns/access-a-bastion-host-by-using-session-manager-and-amazon-ec2-instance-connect.html)
* [terraform documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group)

* [Terraform .tfvars files](https://spacelift.io/blog/terraform-tfvars)
* [secretsmanager](https://docs.aws.amazon.com/secretsmanager/latest/userguide/tutorials_basic.html)
* [rds_cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/rds_cluster)
* [secretsmanager_secret_version](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version)



