resource "tls_private_key" "votingapp_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "votingapp_key" {
  key_name   = "votingapp-${local.student}"
  public_key = tls_private_key.votingapp_key.public_key_openssh
}

resource "local_file" "private_key" {
  content         = tls_private_key.votingapp_key.private_key_pem
  filename        = "${path.module}/../votingapp.pem"
  file_permission = "0600"
}

