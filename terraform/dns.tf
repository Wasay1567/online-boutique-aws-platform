data "cloudflare_zone" "main" {
  filter = {
    name = var.domain_name
  }
}

locals {
  full_domain = "${var.subdomain}.${var.domain_name}"
}

resource "aws_acm_certificate" "cert" {
  domain_name       = var.domain_name
  validation_method = "DNS"

  tags = {
    Environment = "test"
  }

  lifecycle {
    create_before_destroy = true
  }
}


resource "cloudflare_dns_record" "acm_verification" {
  for_each = {
    for dvo in aws_acm_certificate.cert.domain_validation_options :
    dvo.domain_name => {
      name   = trimsuffix(dvo.resource_record_name, ".")
      record = trimsuffix(dvo.resource_record_value, ".")
      type   = dvo.resource_record_type
    }
  }

  zone_id = data.cloudflare_zone.main.id
  name    = each.value.name
  ttl     = 60
  type    = each.value.type
  content = each.value.record
  proxied = false

}

resource "aws_acm_certificate_validation" "cert" {
  certificate_arn         = aws_acm_certificate.cert.arn
  validation_record_fqdns = [for record in cloudflare_dns_record.acm_verification : record.name]
}


resource "cloudflare_dns_record" "primary-cname-record" {
  zone_id = data.cloudflare_zone.main.id
  name    = var.subdomain
  ttl     = 3600
  type    = "CNAME"
  content = kubernetes_ingress_v1.frontend-ingress.status.0.load_balancer.0.ingress.0.hostname
  proxied = false

  depends_on = [kubernetes_ingress_v1.frontend-ingress]
}




