output "hosted_zone_id" {
  description = "Route 53 hosted zone ID (use in letsencrypt-clusterissuer and infrastructure.yaml)"
  value       = aws_route53_zone.main.zone_id
}

output "hosted_zone_nameservers" {
  description = "Nameservers to delegate from the parent domain"
  value       = aws_route53_zone.main.name_servers
}

output "secrets_manager_secret_arn" {
  description = "ARN of the Kuadrant Route 53 credentials secret"
  value       = aws_secretsmanager_secret.kuadrant_route53.arn
}

output "secrets_manager_secret_name" {
  description = "Name of the Kuadrant Route 53 credentials secret (use in ESO chart values)"
  value       = aws_secretsmanager_secret.kuadrant_route53.name
}

output "external_secrets_role_arns" {
  description = "Map of spoke name to ESO IAM role ARN (use in external-secrets-operator chart values)"
  value       = { for k, v in aws_iam_role.eso : k => v.arn }
}

output "loki_role_arns" {
  description = "Map of spoke name to Loki IAM role ARN (use in network-observability-operator chart lokiStack.lokiOperator.roleArn)"
  value       = { for k, v in aws_iam_role.loki : k => v.arn }
}

output "loki_s3_bucket_names" {
  description = "Map of spoke name to Loki S3 bucket name"
  value       = { for k, v in aws_s3_bucket.loki_netobserv : k => v.id }
}

output "loki_secrets_manager_names" {
  description = "Map of spoke name to Loki Secrets Manager secret name (use in externalSecret.remoteKey)"
  value       = { for k, v in aws_secretsmanager_secret.loki_s3 : k => v.name }
}
