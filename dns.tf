resource "cloudflare_dns_record" "quiz" {
  zone_id = var.cloudflare_zone_id
  name    = "quiz.danielsohar.com"
  type    = "A"
  content = aws_eip.builder.public_ip
  ttl     = 60
  proxied = false
}

resource "cloudflare_dns_record" "grafana" {
  zone_id = var.cloudflare_zone_id
  name    = "grafana.danielsohar.com"
  type    = "A"
  content = aws_eip.builder.public_ip
  ttl     = 60
  proxied = false
}