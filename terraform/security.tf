
resource "aws_security_group" "web_server" {
  name        = "votingapp-web-server-sg"
  description = "Allow web traffic and SSH from my IP"
  vpc_id      = aws_vpc.main.id

}

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.web_server.id
  description       = "Allow HTTP traffic for vote application"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"

}

resource "aws_vpc_security_group_ingress_rule" "web_result" {
  security_group_id = aws_security_group.web_server.id
  description       = "Allow traffic for Result application"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 8080
  to_port           = 8080
  ip_protocol       = "tcp"

}

resource "aws_vpc_security_group_ingress_rule" "web_ssh" {
  security_group_id = aws_security_group.web_server.id
  description       = "Allow ssh from my public ip"
  cidr_ipv4         = "45.93.75.166/32"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"

}

resource "aws_security_group" "worker_server" {
  name        = "votingapp-worker-server-sg"
  description = "Secruity group for worker server"
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group" "data_server" {
  name        = "votingapp-data-server-sg"
  description = "secrurity group for Redis and postgreSQL"
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "redis_from_web" {
  security_group_id            = aws_security_group.data_server.id
  referenced_security_group_id = aws_security_group.web_server.id
  description                  = "Allow Redis access from Web server"
  from_port                    = 6379
  to_port                      = 6379
  ip_protocol                  = "tcp"

}

resource "aws_vpc_security_group_ingress_rule" "redis_from_worker" {
  security_group_id            = aws_security_group.data_server.id
  referenced_security_group_id = aws_security_group.worker_server.id
  description                  = "Allow Redis access from worker server"
  from_port                    = 6379
  to_port                      = 6379
  ip_protocol                  = "tcp"

}

resource "aws_vpc_security_group_ingress_rule" "postgres_from_worker" {
  security_group_id            = aws_security_group.data_server.id
  referenced_security_group_id = aws_security_group.worker_server.id
  description                  = "Allow postgreSQL access from worker server"
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"

}

resource "aws_vpc_security_group_ingress_rule" "postgres_from_web" {
  security_group_id            = aws_security_group.data_server.id
  referenced_security_group_id = aws_security_group.web_server.id
  description                  = "Allow postgreSQL access from web server"
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"

}

resource "aws_vpc_security_group_ingress_rule" "worker_ssh_from_web" {
  security_group_id            = aws_security_group.worker_server.id
  referenced_security_group_id = aws_security_group.web_server.id
  description                  = "Allow SSH from web server"
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "data_ssh_from_web" {
  security_group_id            = aws_security_group.data_server.id
  referenced_security_group_id = aws_security_group.web_server.id
  description                  = "Allow SSH from web server"
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "web_all_outbound" {
  security_group_id = aws_security_group.web_server.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "worker_all_outbound" {
  security_group_id = aws_security_group.worker_server.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_egress_rule" "data_all_outbound" {
  security_group_id = aws_security_group.data_server.id
  description       = "Allow all outbound traffic"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}