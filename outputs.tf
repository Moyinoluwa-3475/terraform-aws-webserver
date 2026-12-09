# # PROJECT-TASK1-111111
# output "vpc_id" {
#   description = "ID of the VPC."
#   value       = aws_vpc.main.id
# }

# output "public_subnet_ids" {
#   description = "IDs of the public subnets."
#   value       = aws_subnet.public[*].id
# }

# output "private_subnet_ids" {
#   description = "IDs of the private subnets."
#   value       = aws_subnet.private[*].id
# }

# output "availability_zones" {
#   description = "Availability Zones used by the subnets."
#   value       = local.azs
# }


# PROECT-TASK-2222


# output "instance_id" {
#   description = "EC2 instance ID."
#   value       = aws_instance.web.id
# }

# output "public_ip" {
#   description = "Public IPv4 address of the web server."
#   value       = aws_instance.web.public_ip
# }

# output "public_dns" {
#   description = "Public DNS name of the web server."
#   value       = aws_instance.web.public_dns
# }

# output "website_url" {
#   description = "URL to test with a browser or curl."
#   value       = "http://${aws_instance.web.public_dns}"
# }


#  JENKINS

# output "instance_id" {
#   description = "EC2 instance ID"
#   value       = aws_instance.jenkins.id
# }

# output "public_ip" {
#   description = "Public IP of the instance"
#   value       = aws_instance.jenkins.public_ip
# }

# output "public_dns" {
#   description = "Public DNS name"
#   value       = aws_instance.jenkins.public_dns
# }

# output "jenkins_url" {
#   description = "Jenkins web UI"
#   value       = "http://${aws_instance.jenkins.public_ip}:8080"
# }

# output "ssh_command" {
#   description = "SSH into the instance"
#   value       = "ssh -i <path-to-your-key>.pem ubuntu@${aws_instance.jenkins.public_ip}"
# }

# DEVOPS

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = aws_lb.web.dns_name
}

output "alb_url" {
  description = "URL to open in a browser."
  value       = "http://${aws_lb.web.dns_name}"
}

output "s3_bucket_name" {
  description = "Name of the private S3 bucket the instances can read from."
  value       = aws_s3_bucket.assets.id
}

output "asg_name" {
  description = "Auto Scaling Group name."
  value       = aws_autoscaling_group.web.name
}

output "target_group_arn" {
  description = "Target group ARN (use with aws elbv2 describe-target-health)."
  value       = aws_lb_target_group.web.arn
}

output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.main.id
}

output "private_subnet_ids" {
  description = "Private subnets that hold the EC2 instances."
  value       = aws_subnet.private[*].id
}

output "ecr_repository_url" {
  description = "ECR repository URL, if created."
  value       = var.create_ecr_repository ? aws_ecr_repository.web[0].repository_url : null
}

output "aws_region" {
  description = "Region the stack is deployed in."
  value       = var.aws_region
}
