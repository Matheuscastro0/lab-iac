output "addresses" {
  description = "IP de cada máquina na rede do laboratório"
  value       = { for k, c in docker_container.node : k => c.network_data[0].ip_address }
}

output "names" {
  description = "Nomes das máquinas criadas"
  value       = keys(docker_container.node)
}