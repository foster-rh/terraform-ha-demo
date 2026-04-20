# IAM roles for External Secrets Operator (one per spoke cluster)
# Uses IRSA to allow ESO to read the Kuadrant Route 53 credentials from Secrets Manager

resource "aws_iam_policy" "eso_secrets_access" {
  name        = "connectivity-link-eso-secrets-access"
  description = "Allow External Secrets Operator to read Kuadrant Route 53 credentials"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = concat(
          [aws_secretsmanager_secret.kuadrant_route53.arn],
          [for s in aws_secretsmanager_secret.loki_s3 : s.arn]
        )
      },
      {
        Effect   = "Allow"
        Action   = ["secretsmanager:ListSecrets"]
        Resource = "*"
      }
    ]
  })

  tags = {
    Name    = "connectivity-link-eso-secrets-access"
    Purpose = "ConnectivityLink"
  }
}

resource "aws_iam_role" "eso" {
  for_each = var.spoke_clusters

  name = "connectivity-link-eso-${each.key}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${each.value.oidc_endpoint}"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${each.value.oidc_endpoint}:sub" = "system:serviceaccount:${var.eso_service_account_namespace}:${var.eso_service_account_name}"
          }
        }
      }
    ]
  })

  tags = {
    Name    = "connectivity-link-eso-${each.key}"
    Purpose = "ConnectivityLink"
    Cluster = each.key
  }
}

resource "aws_iam_role_policy_attachment" "eso" {
  for_each = var.spoke_clusters

  role       = aws_iam_role.eso[each.key].name
  policy_arn = aws_iam_policy.eso_secrets_access.arn
}
