# Par de chaves SSH gerado pelo Terraform e mantido na pasta local ignorada pelo Git.
resource "tls_private_key" "lab" {
  algorithm = "ED25519"
}

resource "local_sensitive_file" "private_key" {
  filename             = "${path.module}/../ansible/.keys/lab2_ed25519"
  content              = tls_private_key.lab.private_key_openssh
  file_permission      = "0600"
  directory_permission = "0700"
}

resource "local_file" "public_key" {
  filename        = "${path.module}/../ansible/.keys/lab2_ed25519.pub"
  content         = tls_private_key.lab.public_key_openssh
  file_permission = "0644"
}