#!/bin/bash
# Runs once at first boot on every instance the Auto Scaling Group launches.
set -euxo pipefail
exec > >(tee /var/log/user-data.log) 2>&1

# 1. Update package repositories and 2. install the web server
dnf update -y
dnf install -y httpd

# 3. Create /var/www/html/index.html
cat > /var/www/html/index.html <<'HTML_EOF'
${index_html}
HTML_EOF

# Stamp the page with this instance's ID and AZ (IMDSv2) so load balancing is visible
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
INSTANCE_ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)
sed -i "s/__INSTANCE_ID__/$INSTANCE_ID/; s/__AZ__/$AZ/" /var/www/html/index.html

# 4. Enable and start the web service
systemctl enable --now httpd

# 5. Optional: pull static assets from S3 using the instance role (no access keys anywhere)
mkdir -p /var/www/html/assets
aws s3 cp "s3://${bucket_name}/assets/welcome.txt" /var/www/html/assets/welcome.txt || echo "S3 read skipped"
