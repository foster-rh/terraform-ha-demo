variable "domain" {
  description = "Route 53 hosted zone domain (e.g. apps.example.com)"
  type        = string
}

variable "aws_region" {
  description = "AWS region for Secrets Manager and default Route 53 region"
  type        = string
  default     = "ap-southeast-4"
}

variable "spoke_clusters" {
  description = "Map of spoke cluster name to its OIDC endpoint and cert-manager role name"
  type = map(object({
    oidc_endpoint          = string
    cert_manager_role_name = string
  }))
}

variable "eso_service_account_name" {
  description = "ServiceAccount name used by the External Secrets Operator"
  type        = string
  default     = "external-secrets-sa"
}

variable "eso_service_account_namespace" {
  description = "Namespace of the External Secrets Operator ServiceAccount"
  type        = string
  default     = "external-secrets-operator"
}

variable "parent_zone_id" {
  description = "Route 53 hosted zone ID of the parent domain for NS delegation (leave empty to skip)"
  type        = string
  default     = ""
}

variable "loki_retention_days" {
  description = "Number of days to retain Loki flow data in S3 before expiration"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
