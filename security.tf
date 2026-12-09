# ALB: reachable from the internet on port 80
resource "aws_security_group" "alb" {
  name_prefix = "${var.project_name}-alb-"
  description = "Public ALB"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "${var.project_name}-alb-sg" }

  lifecycle {
    create_before_destroy = true
  }
}

# EC2: reachable ONLY from the ALB security group. No SSH rule, no public IP.
resource "aws_security_group" "web" {
  name_prefix = "${var.project_name}-web-"
  description = "Private web instances"
  vpc_id      = aws_vpc.main.id

  tags = { Name = "${var.project_name}-web-sg" }

  lifecycle {
    create_before_destroy = true
  }
}

# Separate rule resources avoid a circular reference between the two groups.
resource "aws_security_group_rule" "alb_in_http" {
  type              = "ingress"
  description       = "HTTP from allowed clients"
  security_group_id = aws_security_group.alb.id
  protocol          = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_blocks       = var.alb_ingress_cidrs
}

resource "aws_security_group_rule" "alb_out_to_web" {
  type                     = "egress"
  description              = "Forward to web instances only"
  security_group_id        = aws_security_group.alb.id
  protocol                 = "tcp"
  from_port                = 80
  to_port                  = 80
  source_security_group_id = aws_security_group.web.id
}

resource "aws_security_group_rule" "web_in_from_alb" {
  type                     = "ingress"
  description              = "HTTP from the ALB security group only"
  security_group_id        = aws_security_group.web.id
  protocol                 = "tcp"
  from_port                = 80
  to_port                  = 80
  source_security_group_id = aws_security_group.alb.id
}

resource "aws_security_group_rule" "web_out_https" {
  type              = "egress"
  description       = "HTTPS out via NAT (package repos, S3, SSM)"
  security_group_id = aws_security_group.web.id
  protocol          = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_blocks       = ["0.0.0.0/0"]
}
