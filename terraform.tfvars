domain         = "spoke.aws-apac.mobb.cloud"
aws_region     = "ap-southeast-4"
parent_zone_id = "Z05115432H0KLABZHSLUE"

spoke_clusters = {
  dev-spoke-1 = {
    oidc_endpoint          = "oidc.op1.openshiftapps.com/2phkvdfdrib7bt6jdn91om8kamu28n8i"
    cert_manager_role_name = "dev-spoke-1-rosa-cert-manager"
  }
  dev-spoke-2 = {
    oidc_endpoint          = "oidc.op1.openshiftapps.com/2pdmab5tm4cdngl33sd2f69cdak5v7kc"
    cert_manager_role_name = "dev-spoke-2-rosa-cert-manager"
  }
}

tags = {
  Project   = "validated-pattern"
  ManagedBy = "Terraform"
}
