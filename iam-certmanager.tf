# Route 53 policy for cert-manager DNS-01 ACME challenges
# Attaches to the EXISTING cert-manager IAM roles (created by cluster Terraform)
# Does NOT create new roles -- only a new policy and attachments

resource "aws_iam_policy" "certmanager_route53" {
  name        = "connectivity-link-certmanager-route53"
  description = "Allow cert-manager to manage Route 53 records for DNS-01 ACME challenges"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "route53:GetChange"
        Resource = "arn:aws:route53:::change/*"
      },
      {
        Effect = "Allow"
        Action = [
          "route53:ChangeResourceRecordSets",
          "route53:ListResourceRecordSets"
        ]
        Resource = "arn:aws:route53:::hostedzone/${aws_route53_zone.main.zone_id}"
      },
      {
        Effect   = "Allow"
        Action   = "route53:ListHostedZonesByName"
        Resource = "*"
      }
    ]
  })

  tags = {
    Name    = "connectivity-link-certmanager-route53"
    Purpose = "ConnectivityLink"
  }
}

resource "aws_iam_role_policy_attachment" "certmanager_route53" {
  for_each = var.spoke_clusters

  role       = each.value.cert_manager_role_name
  policy_arn = aws_iam_policy.certmanager_route53.arn
}
