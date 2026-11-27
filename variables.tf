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

variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type (Jenkins needs ~2GB RAM, so avoid t2.micro)"
  type        = string
  default     = "t3.small"
}

variable "key_pair_name" {
  description = "Name for the new EC2 key pair Terraform will create"
  type        = string
  default     = "mylinuxkey-tf"
}

variable "instance_name" {
  description = "Name tag for the instance"
  type        = string
  default     = "jenkins-practice"
}