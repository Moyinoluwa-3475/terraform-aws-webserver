data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "web" {
  name_prefix        = "${var.project_name}-ec2-"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

# Least privilege: read objects under assets/ in ONE bucket. Nothing else.
data "aws_iam_policy_document" "s3_read" {
  statement {
    sid       = "ReadAssetObjects"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.assets.arn}/assets/*"]
  }
}

resource "aws_iam_role_policy" "s3_read" {
  name   = "s3-read-assets"
  role   = aws_iam_role.web.id
  policy = data.aws_iam_policy_document.s3_read.json
}

# Optional: Session Manager access instead of SSH
resource "aws_iam_role_policy_attachment" "ssm" {
  count      = var.enable_ssm ? 1 : 0
  role       = aws_iam_role.web.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "web" {
  name_prefix = "${var.project_name}-ec2-"
  role        = aws_iam_role.web.name
}
