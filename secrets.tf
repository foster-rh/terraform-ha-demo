resource "aws_secretsmanager_secret" "kuadrant_route53" {
  name        = "connectivity-link-route53-credentials"
  description = "AWS credentials for Kuadrant dns-operator Route 53 access (update with real values after apply)"

  tags = {
    Name    = "connectivity-link-route53-credentials"
    Purpose = "ConnectivityLink"
  }
}

resource "aws_secretsmanager_secret_version" "kuadrant_route53" {
  secret_id = aws_secretsmanager_secret.kuadrant_route53.id
  secret_string = jsonencode({
    AWS_ACCESS_KEY_ID     = "CHANGEME"
    AWS_SECRET_ACCESS_KEY = "CHANGEME"
    AWS_REGION            = var.aws_region
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}
