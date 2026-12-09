# Optional Amazon ECR repository for the container-image workflow (see README, section 7)
resource "aws_ecr_repository" "web" {
  count                = var.create_ecr_repository ? 1 : 0
  name                 = "${var.project_name}-web"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }
}
