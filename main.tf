# CREATING A NETWORK INFRASTRUCTURE
# # # Creating a VPC
# # resource "aws_vpc" "proj-vpc" {
# #   cidr_block = "10.0.0.0/16"
# # }

# # # Create an Internet Gateway
# # resource "aws_internet_gateway" "proj-ig" {
# #   vpc_id = aws_vpc.proj-vpc.id

# #   tags = {
# #     Name = "gateway1"
# #   }
# # }

# # # Setting up the route table
# # resource "aws_route_table" "proj-rt" {
# #   vpc_id = aws_vpc.proj-vpc.id

# #   route {
# #     # pointing to the internet
# #     cidr_block = "0.0.0.0/0"
# #     gateway_id = aws_internet_gateway.proj-ig.id
# #   }

# #   /*# route {
# #   #   ipv6_cidr_block = "::/0"
# #   #   gateway_id      = aws_internet_gateway.proj-ig.id
# #   # }*/

# #   tags = {
# #     Name = "rt1"
# #   }
# # }

# # # Setting up the subnet
# # resource "aws_subnet" "proj-subnet" {
# #   vpc_id            = aws_vpc.proj-vpc.id
# #   cidr_block        = "10.0.1.0/24"
# #   availability_zone = "us-east-1b"

# #   tags = {
# #     Name = "subnet1"
# #   }
# # }

# # # Associating the subnet with the route table
# # resource "aws_route_table_association" "proj-rt-sub-assoc" {
# #   subnet_id      = aws_subnet.proj-subnet.id
# #   route_table_id = aws_route_table.proj-rt.id
# # }

# # # Creating a Security Group
# # resource "aws_security_group" "proj-sg" {
# #   name        = "proj-sg"
# #   description = "Enable web traffic for the project"
# #   vpc_id      = aws_vpc.proj-vpc.id

# #   ingress {
# #     description = "HTTPS traffic"
# #     from_port   = 443
# #     to_port     = 443
# #     protocol    = "tcp"
# #     cidr_blocks = ["0.0.0.0/0"]
# #   }

# #   ingress {
# #     description = "HTTP traffic"
# #     from_port   = 80
# #     to_port     = 80
# #     protocol    = "tcp"
# #     cidr_blocks = ["0.0.0.0/0"]
# #   }

# #   ingress {
# #     description = "SSH port"
# #     from_port   = 22
# #     to_port     = 22
# #     protocol    = "tcp"
# #     cidr_blocks = ["0.0.0.0/0"]
# #   }

# #   egress {
# #     from_port        = 0
# #     to_port          = 0
# #     protocol         = "-1"
# #     cidr_blocks      = ["0.0.0.0/0"]
# #     /*ipv6_cidr_blocks = ["::/0"]*/
# #   }

# #   tags = {
# #     Name = "proj-sg1"
# #   }
# # }

# # # Attaching an elastic IP to the instance
# # resource "aws_eip" "proj-eip" {
# #   domain   = "vpc"
# #   instance = aws_instance.proj-instance.id

# #   depends_on = [aws_internet_gateway.proj-ig]
# # }

# # # Creating an EC2 instance
# # resource "aws_instance" "proj-instance" {
# #   ami               = "ami-0d27e0fb3bac4d724"
# #   instance_type     = "t3.micro"
# #   availability_zone = "us-east-1b"
# #   subnet_id         = aws_subnet.proj-subnet.id
# #   vpc_security_group_ids = [aws_security_group.proj-sg.id]
# #   key_name          = "mylinuxkey" 

# #   user_data = <<-EOF
# #     #!/bin/bash
# #     yum update -y
# #     yum install -y httpd
# #     systemctl start httpd
# #     systemctl enable httpd
# #     echo "<h1>Hello from $(hostname -f)</h1>" > /var/www/html/index.html
# #   EOF

# #   tags = {
# #     Name = "project-instance"
# #   }
# # }


# RELATIONAL DATABASES
# data "aws_availability_zones" "available" {
#   state = "available"
# }

# # ---------------------------------------------------------------------------
# # Network: VPC, Internet Gateway, route table, subnets
# # ---------------------------------------------------------------------------

# resource "aws_vpc" "main" {
#   cidr_block           = var.vpc_cidr
#   enable_dns_support   = true
#   enable_dns_hostnames = true # needed so the RDS endpoint resolves to its public IP

#   tags = {
#     Name = "mysql-vpc"
#   }
# }

# resource "aws_internet_gateway" "gw" {
#   vpc_id = aws_vpc.main.id

#   tags = {
#     Name = "mysql-igw"
#   }
# }

# resource "aws_route_table" "public" {
#   vpc_id = aws_vpc.main.id

#   route {
#     cidr_block = "0.0.0.0/0"
#     gateway_id = aws_internet_gateway.gw.id
#   }

#   tags = {
#     Name = "mysql-public-rt"
#   }
# }

# # RDS requires a subnet group spanning at least two availability zones
# resource "aws_subnet" "db" {
#   count = 2

#   vpc_id                  = aws_vpc.main.id
#   cidr_block              = var.subnet_cidrs[count.index]
#   availability_zone       = data.aws_availability_zones.available.names[count.index]
#   map_public_ip_on_launch = true

#   tags = {
#     Name = "mysql-subnet-${count.index + 1}"
#   }
# }

# resource "aws_route_table_association" "db" {
#   count = 2

#   subnet_id      = aws_subnet.db[count.index].id
#   route_table_id = aws_route_table.public.id
# }

# # ---------------------------------------------------------------------------
# # Security group: allow MySQL (3306)
# # ---------------------------------------------------------------------------

# resource "aws_security_group" "mysql" {
#   name        = "mysql-sg"
#   description = "Allow MySQL access"
#   vpc_id      = aws_vpc.main.id

#   ingress {
#     description = "MySQL"
#     from_port   = 3306
#     to_port     = 3306
#     protocol    = "tcp"
#     cidr_blocks = [var.allowed_cidr]
#   }

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   tags = {
#     Name = "mysql-sg"
#   }
# }

# # ---------------------------------------------------------------------------
# # RDS MySQL instance
# # ---------------------------------------------------------------------------

# resource "aws_db_subnet_group" "main" {
#   name       = "mysql-subnet-group"
#   subnet_ids = aws_subnet.db[*].id

#   tags = {
#     Name = "mysql-subnet-group"
#   }
# }

# resource "aws_db_instance" "mysql" {
#   identifier        = "mysql-db"
#   engine            = "mysql"
#   engine_version    = var.db_engine_version
#   instance_class    = var.db_instance_class
#   allocated_storage = var.db_allocated_storage

#   db_name  = var.db_name
#   username = var.db_username
#   password = var.db_password

#   db_subnet_group_name   = aws_db_subnet_group.main.name
#   vpc_security_group_ids = [aws_security_group.mysql.id]

#   # Public so you can connect from SQLElectron on your local machine
#   publicly_accessible = true

#   skip_final_snapshot = true # lets `terraform destroy` finish without a snapshot

#   # The instance needs the internet gateway and routes in place to be reachable
#   depends_on = [
#     aws_internet_gateway.gw,
#     aws_route_table_association.db,
#   ]

#   tags = {
#     Name = "mysql-db"
#   }
# }

# PROJECT-TASK-11111


# data "aws_availability_zones" "available" {
#   state = "available"
# }

# locals {
#   name_prefix = "${var.project_name}-${var.environment}"

#   common_tags = {
#     Project     = var.project_name
#     Student     = var.student
#     Environment = var.environment
#     ManagedBy   = "terraform"
#   }

#   # Two different Availability Zones.
#   azs = slice(data.aws_availability_zones.available.names, 0, 2)

#   # /24 subnets carved out of the /16: 10.10.0.0/24, 10.10.1.0/24 (public)
#   #                                   10.10.10.0/24, 10.10.11.0/24 (private)
#   public_subnet_cidrs  = [for i in range(2) : cidrsubnet(var.vpc_cidr, 8, i)]
#   private_subnet_cidrs = [for i in range(2) : cidrsubnet(var.vpc_cidr, 8, i + 10)]
# }

# # ---------------- VPC ----------------
# resource "aws_vpc" "main" {
#   cidr_block           = var.vpc_cidr
#   enable_dns_support   = true
#   enable_dns_hostnames = true

#   tags = {
#     Name = "project1-vpc"
#   }
# }

# # ---------------- Internet Gateway ----------------
# resource "aws_internet_gateway" "main" {
#   vpc_id = aws_vpc.main.id

#   tags = {
#     Name = "project1-igw"
#   }
# }

# # ---------------- Subnets ----------------
# resource "aws_subnet" "public" {
#   count = 2

#   vpc_id                  = aws_vpc.main.id
#   cidr_block              = local.public_subnet_cidrs[count.index]
#   availability_zone       = local.azs[count.index]
#   map_public_ip_on_launch = true

#   tags = {
#     Name = "project1-public-subnet-${count.index + 1}"
#     Tier = "public"
#   }
# }

# resource "aws_subnet" "private" {
#   count = 2

#   vpc_id            = aws_vpc.main.id  
#   cidr_block        = local.private_subnet_cidrs[count.index]
#   availability_zone = local.azs[count.index]

#   tags = {
#     Name = "project1-private-subnet-${count.index + 1}"
#     Tier = "private"
#   }
# }

# # ---------------- Routing ----------------
# resource "aws_route_table" "public" {
#   vpc_id = aws_vpc.main.id

#   route {
#     cidr_block = "0.0.0.0/0"
#     gateway_id = aws_internet_gateway.main.id
#   }

#   tags = {
#     Name = "project1-public-rt"
#   }
# }

# resource "aws_route_table_association" "public" {
#   count = 2

#   subnet_id      = aws_subnet.public[count.index].id
#   route_table_id = aws_route_table.public.id

# }

# # Private route table: local VPC routing only. No NAT Gateway (extra cost, needs trainer approval).
# resource "aws_route_table" "private" {
#   vpc_id = aws_vpc.main.id

#   tags = {
#     Name = "project1-private-rt"
#   }
# }

# resource "aws_route_table_association" "private" {
#   count = 2

#   subnet_id      = aws_subnet.private[count.index].id
#   route_table_id = aws_route_table.private.id
# }


# PROJECT-TASK-2222


# locals {
#   # name_prefix = "${var.project_name}-${var.environment}"

#   common_tags = {
#     Project     = var.project_name
#     Student     = var.student
#     Environment = var.environment
#     ManagedBy   = "terraform"
#   }
# }

# data "aws_availability_zones" "available" {
#   state = "available"
# }

# # Current Amazon Linux 2023 AMI via the public SSM parameter (no hard-coded AMI ID).
# data "aws_ssm_parameter" "al2023" {
#   name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
# }

# # ---------------- Minimal network (self-contained, so the default VPC is not required) ----------------
# resource "aws_vpc" "main" {
#   cidr_block           = var.vpc_cidr
#   enable_dns_support   = true
#   enable_dns_hostnames = true

#   tags = {
#     Name = "project2-vpc"
#   }
# }

# resource "aws_internet_gateway" "main" {
#   vpc_id = aws_vpc.main.id

#   tags = {
#     Name = "project2-igw"
#   }
# }

# resource "aws_subnet" "public" {
#   vpc_id                  = aws_vpc.main.id
#   cidr_block              = var.public_subnet_cidr
#   availability_zone       = data.aws_availability_zones.available.names[0]
#   map_public_ip_on_launch = true

#   tags = {
#     Name = "project2-public-subnet"
#   }
# }

# resource "aws_route_table" "public" {
#   vpc_id = aws_vpc.main.id

#   route {
#     cidr_block = "0.0.0.0/0"
#     gateway_id = aws_internet_gateway.main.id
#   }

#   tags = {
#     Name = "project2-public-rt"
#   }
# }

# resource "aws_route_table_association" "public" {
#   subnet_id      = aws_subnet.public.id
#   route_table_id = aws_route_table.public.id
# }

# # ---------------- Security group ----------------
# resource "aws_security_group" "web" {
#   name        = "project2-web-sg"
#   description = "Web server: HTTP from an approved range only"
#   vpc_id      = aws_vpc.main.id

#   tags = {
#     Name = "project2-web-sg"
#   }
# }

# resource "aws_vpc_security_group_ingress_rule" "http" {
#   security_group_id = aws_security_group.web.id
#   description       = "HTTP from approved source range"
#   ip_protocol       = "tcp"
#   from_port         = 80
#   to_port           = 80
#   cidr_ipv4         = var.allowed_http_cidr
# }

# # SSH rule is created ONLY when allowed_ssh_cidr is set (never 0.0.0.0/0 - see validation).
# resource "aws_vpc_security_group_ingress_rule" "ssh" {
#   count = var.allowed_ssh_cidr == null ? 0 : 1

#   security_group_id = aws_security_group.web.id
#   description       = "SSH from my approved IP only"
#   ip_protocol       = "tcp"
#   from_port         = 22
#   to_port           = 22
#   cidr_ipv4         = var.allowed_ssh_cidr
# }

# # Outbound is needed so the instance can download packages during user_data.
# resource "aws_vpc_security_group_egress_rule" "all_out" {
#   security_group_id = aws_security_group.web.id
#   description       = "Allow all outbound"
#   ip_protocol       = "-1"
#   cidr_ipv4         = "0.0.0.0/0"
# }

# # ---------------- EC2 web server ----------------
# resource "aws_instance" "web" {
#   ami                    = data.aws_ssm_parameter.al2023.value
#   instance_type          = var.instance_type
#   subnet_id              = aws_subnet.public.id
#   vpc_security_group_ids = [aws_security_group.web.id]

#   # Re-create the instance if the bootstrap script changes.
#   user_data_replace_on_change = true
#   user_data                   = <<-EOT
#     #!/bin/bash
#     dnf install -y httpd
#     systemctl enable --now httpd
#     cat > /var/www/html/index.html <<'HTML'
#     <!DOCTYPE html>
#     <html lang="en">
#       <head><meta charset="utf-8"><title>${var.project_name}</title></head>
#       <body>
#         <h1>${var.project_name}</h1>
#         <p>Environment: ${var.environment}</p>
#         <p>Deployed with Terraform - Student: ${var.student}</p>
#       </body>
#     </html>
#     HTML
#   EOT

#   # Require IMDSv2 (blocks simple SSRF-style credential theft).
#   metadata_options {
#     http_tokens   = "required"
#     http_endpoint = "enabled"
#   }

#   root_block_device {
#     volume_size = 8
#     volume_type = "gp3"
#     encrypted   = true
#   }

#   tags = {
#     Name = "project2-web"
#   }
# }



# JENKINS


# Latest Ubuntu 22.04 LTS AMI
# terraform {
  
#   required_providers {
#     aws = {
#       source  = "hashicorp/aws"
#       version = "~> 6.0"
#     }
#     tls = {
#       source  = "hashicorp/tls"
#       version = "~> 4.0"
#     }
#     local = {
#       source  = "hashicorp/local"
#       version = "~> 2.0"
#     }
#   }
# }


# --- Key pair (generated by Terraform) ---
# resource "tls_private_key" "jenkins" {
#   algorithm = "RSA"
#   rsa_bits  = 4096
# }

# resource "aws_key_pair" "jenkins" {
#   key_name   = var.key_pair_name
#   public_key = tls_private_key.jenkins.public_key_openssh
# }

# resource "local_file" "private_key" {
#   content         = tls_private_key.jenkins.private_key_pem
#   filename        = "${path.module}/${var.key_pair_name}.pem"
#   file_permission = "0400"
# }

# # --- AMI ---
# data "aws_ami" "ubuntu" {
#   most_recent = true
#   owners      = ["099720109477"] # Canonical

#   filter {
#     name   = "name"
#     values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
#   }

#   filter {
#     name   = "virtualization-type"
#     values = ["hvm"]
#   }
# }

# # --- Security group ---
# resource "aws_security_group" "jenkins_sg" {
#   name        = "${var.instance_name}-sg"
#   description = "Jenkins practice - all TCP open"

#   ingress {
#     description = "All TCP from anywhere"
#     from_port   = 0
#     to_port     = 65535
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   egress {
#     description = "All outbound"
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   tags = {
#     Name = "${var.instance_name}-sg"
#   }
# }

# # --- EC2 instance ---
# resource "aws_instance" "jenkins" {
#   ami                    = data.aws_ami.ubuntu.id
#   instance_type          = var.instance_type
#   key_name               = aws_key_pair.jenkins.key_name
#   vpc_security_group_ids = [aws_security_group.jenkins_sg.id]

#   root_block_device {
#     volume_size = 20
#     volume_type = "gp3"
#   }

#   user_data = <<-EOF
#     #!/bin/bash
#     apt-get update -y
#     apt-get install -y fontconfig openjdk-17-jre
#     wget -O /usr/share/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key
#     echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" > /etc/apt/sources.list.d/jenkins.list
#     apt-get update -y
#     apt-get install -y jenkins
#     systemctl enable --now jenkins
#   EOF

#   tags = {
#     Name = var.instance_name
#   }
# }

# DEVOPS

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  az_count  = length(var.public_subnet_cidrs)
  azs       = slice(data.aws_availability_zones.available.names, 0, local.az_count)
  nat_count = var.single_nat_gateway ? 1 : local.az_count
}

# ---------------------------------------------------------------- VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.project_name}-vpc" }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "${var.project_name}-igw" }
}

# ---------------------------------------------------------------- Subnets
resource "aws_subnet" "public" {
  count                   = local.az_count
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false

  tags = { Name = "${var.project_name}-public-${local.azs[count.index]}", Tier = "public" }
}

resource "aws_subnet" "private" {
  count                   = local.az_count
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.private_subnet_cidrs[count.index]
  availability_zone       = local.azs[count.index]
  map_public_ip_on_launch = false

  tags = { Name = "${var.project_name}-private-${local.azs[count.index]}", Tier = "private" }
}

# ---------------------------------------------------------------- NAT (outbound only, for package installs)
resource "aws_eip" "nat" {
  count  = local.nat_count
  domain = "vpc"
  tags   = { Name = "${var.project_name}-nat-eip-${count.index}" }
}

resource "aws_nat_gateway" "main" {
  count         = local.nat_count
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id
  tags          = { Name = "${var.project_name}-nat-${count.index}" }

  depends_on = [aws_internet_gateway.main]
}

# ---------------------------------------------------------------- Routing
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = { Name = "${var.project_name}-public-rt" }
}

resource "aws_route_table_association" "public" {
  count          = local.az_count
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  count  = local.az_count
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.main[var.single_nat_gateway ? 0 : count.index].id
  }

  tags = { Name = "${var.project_name}-private-rt-${count.index}" }
}

resource "aws_route_table_association" "private" {
  count          = local.az_count
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}

# ---------------------------------------------------------------- S3 bucket (private)
resource "aws_s3_bucket" "assets" {
  bucket_prefix = var.bucket_name_prefix
  force_destroy = true # lets `terraform destroy` clean up after testing
}

resource "aws_s3_bucket_public_access_block" "assets" {
  bucket                  = aws_s3_bucket.assets.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "assets" {
  bucket = aws_s3_bucket.assets.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "assets" {
  bucket = aws_s3_bucket.assets.id

  versioning_configuration {
    status = "Enabled"
  }
}

# A sample object under the allowed prefix, used to prove the IAM role can read from S3
resource "aws_s3_object" "welcome" {
  bucket       = aws_s3_bucket.assets.id
  key          = "assets/welcome.txt"
  content      = "Hello from S3 - read with the EC2 instance role, no access keys.\n"
  content_type = "text/plain"
}

# ---------------------------------------------------------------- Load balancer
resource "aws_lb" "web" {
  name               = "${var.project_name}-alb"
  load_balancer_type = "application"
  internal           = false
  security_groups    = [aws_security_group.alb.id]
  subnets            = aws_subnet.public[*].id

  drop_invalid_header_fields = true
  tags                       = { Name = "${var.project_name}-alb" }
}

resource "aws_lb_target_group" "web" {
  name        = "${var.project_name}-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "instance"

  deregistration_delay = 30

  health_check {
    path                = "/index.html"
    matcher             = "200"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

# ---------------------------------------------------------------- Launch template
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_launch_template" "web" {
  name_prefix            = "${var.project_name}-lt-"
  image_id               = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  update_default_version = true
  vpc_security_group_ids = [aws_security_group.web.id]

  iam_instance_profile {
    name = aws_iam_instance_profile.web.name
  }

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    bucket_name = aws_s3_bucket.assets.id
    index_html  = file("${path.module}/index.html")
  }))

  monitoring {
    enabled = true # 1-minute metrics so scaling reacts quickly
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 only
    http_put_response_hop_limit = 2          # 2 so containers can reach IMDS
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 8
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"
    tags          = { Name = "${var.project_name}-web" }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ---------------------------------------------------------------- Auto Scaling Group
resource "aws_autoscaling_group" "web" {
  name                = "${var.project_name}-asg"
  min_size            = var.asg_min_size
  desired_capacity    = var.asg_desired_capacity
  max_size            = var.asg_max_size
  vpc_zone_identifier = aws_subnet.private[*].id # private subnets only

  target_group_arns         = [aws_lb_target_group.web.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 120
  default_instance_warmup   = 120
  metrics_granularity       = "1Minute"

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 50
    }
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-web"
    propagate_at_launch = true
  }

  lifecycle {
    ignore_changes = [desired_capacity] # let scaling policies own the live value
  }
}
