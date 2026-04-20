# S3 buckets for Loki network observability flow storage (one per spoke)

resource "aws_s3_bucket" "loki_netobserv" {
  for_each = var.spoke_clusters

  bucket = "${each.key}-netobserv-loki"

  tags = {
    Name    = "${each.key}-netobserv-loki"
    Purpose = "LokiStack"
    Cluster = each.key
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "loki_netobserv" {
  for_each = var.spoke_clusters

  bucket = aws_s3_bucket.loki_netobserv[each.key].id

  rule {
    id     = "expire-old-flows"
    status = "Enabled"

    expiration {
      days = var.loki_retention_days
    }
  }
}

# IAM policy for Loki S3 access
resource "aws_iam_policy" "loki_s3_access" {
  name        = "netobserv-loki-s3-access"
  description = "Allow Loki to read/write network observability flow data in S3"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject"
        ]
        Resource = flatten([
          for k, bucket in aws_s3_bucket.loki_netobserv : [
            bucket.arn,
            "${bucket.arn}/*"
          ]
        ])
      }
    ]
  })

  tags = {
    Name    = "netobserv-loki-s3-access"
    Purpose = "LokiStack"
  }
}

# IAM role per spoke with OIDC trust for Loki ServiceAccounts
resource "aws_iam_role" "loki" {
  for_each = var.spoke_clusters

  name = "${each.key}-loki-netobserv"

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
            "${each.value.oidc_endpoint}:sub" = "system:serviceaccount:netobserv:loki"
          }
        }
      }
    ]
  })

  tags = {
    Name    = "${each.key}-loki-netobserv"
    Purpose = "LokiStack"
    Cluster = each.key
  }
}

resource "aws_iam_role_policy_attachment" "loki" {
  for_each = var.spoke_clusters

  role       = aws_iam_role.loki[each.key].name
  policy_arn = aws_iam_policy.loki_s3_access.arn
}

# AWS Secrets Manager secret per spoke for Loki S3 configuration
# ESO syncs this to the netobserv namespace as the LokiStack storage secret
resource "aws_secretsmanager_secret" "loki_s3" {
  for_each = var.spoke_clusters

  name        = "${each.key}-loki-netobserv-s3"
  description = "Loki S3 storage config for network observability on ${each.key}"

  tags = {
    Name    = "${each.key}-loki-netobserv-s3"
    Purpose = "LokiStack"
    Cluster = each.key
  }
}

resource "aws_secretsmanager_secret_version" "loki_s3" {
  for_each = var.spoke_clusters

  secret_id = aws_secretsmanager_secret.loki_s3[each.key].id
  secret_string = jsonencode({
    audience    = "openshift"
    bucketnames = aws_s3_bucket.loki_netobserv[each.key].id
    region      = var.aws_region
    role_arn    = aws_iam_role.loki[each.key].arn
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}
