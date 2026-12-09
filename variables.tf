# variable "aws_region" {
#   description = "AWS region to deploy into"
#   type        = string
#   default     = "us-east-1"
# }

# variable "vpc_cidr" {
#   description = "CIDR block for the VPC"
#   type        = string
#   default     = "10.0.0.0/16"
# }

# variable "subnet_cidrs" {
#   description = "CIDR blocks for the two subnets (RDS needs subnets in at least two availability zones)"
#   type        = list(string)
#   default     = ["10.0.1.0/24", "10.0.2.0/24"]
# }

# variable "allowed_cidr" {
#   description = "CIDR allowed to reach MySQL on port 3306. Use your own IP (e.g. 203.0.113.4/32) where possible."
#   type        = string
#   default     = "0.0.0.0/0"
# }

# variable "db_name" {
#   description = "Name of the initial database"
#   type        = string
#   default     = "mydb"
# }

# variable "db_username" {
#   description = "Master username for the database"
#   type        = string
#   default     = "admin"
# }

# variable "db_password" {
#   description = "Master password for the database"
#   type        = string
#   sensitive   = true
# }

# variable "db_instance_class" {
#   description = "RDS instance class"
#   type        = string
#   default     = "db.t3.micro"
# }

# variable "db_allocated_storage" {
#   description = "Allocated storage in GiB"
#   type        = number
#   default     = 20
# }

# variable "db_engine_version" {
#   description = "MySQL engine version"
#   type        = string
#   default     = "8.4"
# }

# PROJECT-TASK-1111


# variable "region" {
#   description = "AWS region to deploy into (use the region approved by your trainer)."
#   type        = string
#   default     = "us-east-1"
# }

# variable "vpc_cidr" {
#   description = "CIDR block for the VPC."
#   type        = string
#   default     = "10.10.0.0/16"

#   validation {
#     condition     = can(cidrhost(var.vpc_cidr, 0))
#     error_message = "vpc_cidr must be a valid IPv4 CIDR block, for example 10.10.0.0/16."
#   }
# }

# variable "project_name" {
#   description = "Short project name used in resource names and the Project tag."
#   type        = string
#   default     = "iac-network"
# }

# variable "environment" {
#   description = "Environment label used in names and the Environment tag."
#   type        = string
#   default     = "dev"
# }

# variable "student" {
#   description = "Your name or ID, used for the Student tag."
#   type        = string
#   default     = "student"
# }


# PROJECT TASK 2222


# variable "region" {
#   description = "AWS region (use the region approved by your trainer)."
#   type        = string
#   default     = "us-east-1"
# }

# variable "project_name" {
#   description = "Project name used in names and tags."
#   type        = string
#   default     = "iac-webserver"
# }

# variable "environment" {
#   description = "Environment name (used in names, tags and the web page)."
#   type        = string
#   default     = "dev"
# }

# variable "student" {
#   description = "Your name or ID for the Student tag."
#   type        = string
#   default     = "student"
# }

# variable "instance_type" {
#   description = "EC2 instance type. Pick a Free Tier-eligible type for your account/region."
#   type        = string
#   default     = "t3.micro"
# }

# variable "allowed_http_cidr" {
#   description = "Approved source CIDR for HTTP (TCP 80), e.g. your public IP as 203.0.113.25/32. No default on purpose."
#   type        = string

#   validation {
#     condition     = can(cidrhost(var.allowed_http_cidr, 0))
#     error_message = "allowed_http_cidr must be a valid IPv4 CIDR block."
#   }
# }

# variable "allowed_ssh_cidr" {
#   description = "Optional: your own IP as /32 for SSH (TCP 22). Leave null to create NO SSH rule."
#   type        = string
#   default     = null

#   validation {
#     condition     = var.allowed_ssh_cidr == null ? true : (can(cidrhost(var.allowed_ssh_cidr, 0)) && var.allowed_ssh_cidr != "0.0.0.0/0")
#     error_message = "allowed_ssh_cidr must be a valid CIDR and must never be 0.0.0.0/0."
#   }
# }

# variable "vpc_cidr" {
#   description = "CIDR for the VPC created by this project."
#   type        = string
#   default     = "10.20.0.0/16"
# }

# variable "public_subnet_cidr" {
#   description = "CIDR for the public subnet."
#   type        = string
#   default     = "10.20.1.0/24"
# }




#  JENKINS

# variable "aws_region" {
#   description = "AWS region to deploy into"
#   type        = string
#   default     = "us-east-1"
# }

# variable "instance_type" {
#   description = "EC2 instance type (Jenkins needs ~2GB RAM, so avoid t2.micro)"
#   type        = string
#   default     = "t3.small"
# }

# variable "key_pair_name" {
#   description = "Name for the new EC2 key pair Terraform will create"
#   type        = string
#   default     = "mylinuxkey-tf"
# }

# variable "instance_name" {
#   description = "Name tag for the instance"
#   type        = string
#   default     = "jenkins-practice"
# }

# DEVOPS

variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name prefix applied to all resources."
  type        = string
  default     = "startup-web"
}

variable "environment" {
  description = "Environment label used in tags."
  type        = string
  default     = "dev"
}

# ---------- Networking ----------
variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDRs for the public subnets (ALB, NAT). One per Availability Zone, at least two."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDRs for the private subnets (EC2 instances). One per Availability Zone, at least two."
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "single_nat_gateway" {
  description = "true = one shared NAT Gateway (cheaper); false = one NAT Gateway per AZ (highly available)."
  type        = bool
  default     = true
}

variable "alb_ingress_cidrs" {
  description = "CIDR blocks allowed to reach the ALB on port 80."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# ---------- Compute ----------
variable "instance_type" {
  description = "EC2 instance type for the web servers."
  type        = string
  default     = "t3.micro"
}

variable "enable_ssm" {
  description = "Attach AmazonSSMManagedInstanceCore so instances can be reached with Session Manager (no SSH, no open ports). Needed for the CPU load test."
  type        = bool
  default     = false
}

# ---------- Auto Scaling ----------
variable "asg_min_size" {
  description = "Minimum number of instances."
  type        = number
  default     = 1
}

variable "asg_desired_capacity" {
  description = "Initial desired number of instances."
  type        = number
  default     = 1
}

variable "asg_max_size" {
  description = "Maximum number of instances."
  type        = number
  default     = 3
}

variable "scale_out_cpu_threshold" {
  description = "Scale out when average ASG CPU is greater than this percentage."
  type        = number
  default     = 80
}

variable "scale_in_cpu_threshold" {
  description = "Scale in when average ASG CPU is lower than this percentage."
  type        = number
  default     = 60
}

variable "scale_cooldown_seconds" {
  description = "Cooldown after a scaling action, to avoid oscillation."
  type        = number
  default     = 300
}

variable "alarm_period_seconds" {
  description = "CloudWatch alarm period (EC2 basic monitoring publishes every 5 minutes; detailed monitoring is enabled below, so 60 works)."
  type        = number
  default     = 60
}

variable "alarm_evaluation_periods" {
  description = "Consecutive periods the threshold must be breached before the alarm fires."
  type        = number
  default     = 2
}

# ---------- S3 / container registry ----------
variable "bucket_name_prefix" {
  description = "Prefix for the S3 bucket. AWS appends a unique suffix, so the name never collides globally."
  type        = string
  default     = "startup-web-assets-"
}

variable "create_ecr_repository" {
  description = "Also create an Amazon ECR repository for the container image workflow."
  type        = bool
  default     = true
}
