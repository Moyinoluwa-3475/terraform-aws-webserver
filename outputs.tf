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

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.jenkins.id
}

output "public_ip" {
  description = "Public IP of the instance"
  value       = aws_instance.jenkins.public_ip
}

output "public_dns" {
  description = "Public DNS name"
  value       = aws_instance.jenkins.public_dns
}

output "jenkins_url" {
  description = "Jenkins web UI"
  value       = "http://${aws_instance.jenkins.public_ip}:8080"
}

output "ssh_command" {
  description = "SSH into the instance"
  value       = "ssh -i <path-to-your-key>.pem ubuntu@${aws_instance.jenkins.public_ip}"
}