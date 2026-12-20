output "node_addresses" {
  description = "IP de cada máquina na rede do laboratório"
  value       = module.nodes.addresses
}

output "load_balancer_url" {
  description = "Endereço do balanceador no seu Windows"
  value       = "http://localhost:8081"
}

output "vault_url" {
  description = "Interface do Vault (token: root)"
  value       = "http://localhost:8200"
}

output "db_password" {
  description = "Senha do banco gerada pelo Terraform e guardada no Vault"
  value       = random_password.svc["db"].result
  sensitive   = true
}