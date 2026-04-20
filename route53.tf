resource "aws_route53_zone" "main" {
  name    = var.domain
  comment = "Connectivity Link DNS zone for weighted traffic switching"

  tags = {
    Name    = var.domain
    Purpose = "ConnectivityLink"
  }
}

resource "aws_route53_record" "ns_delegation" {
  count   = var.parent_zone_id != "" ? 1 : 0
  zone_id = var.parent_zone_id
  name    = var.domain
  type    = "NS"
  ttl     = 300
  records = aws_route53_zone.main.name_servers
}
