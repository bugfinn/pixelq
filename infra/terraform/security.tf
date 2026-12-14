resource "aws_security_group" "app" {
  name        = "pixelq-demo-app-sg"
  description = "PixelQ demo server: no inbound by default, all outbound"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "pixelq-demo-app-sg"
  }
}

resource "aws_vpc_security_group_egress_rule" "all_out" {
  security_group_id = aws_security_group.app.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "http" {
  count = var.http_allowed_cidr == "" ? 0 : 1

  security_group_id = aws_security_group.app.id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = var.http_allowed_cidr
}