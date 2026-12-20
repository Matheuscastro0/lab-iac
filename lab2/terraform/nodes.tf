module "nodes" {
  source = "./modules/nodes"

  nodes          = var.nodes
  project        = var.project
  image_id       = docker_image.node.image_id
  network_name   = data.docker_network.lab.name
  authorized_key = tls_private_key.lab.public_key_openssh
}

# Diz ao Terraform que o recurso apenas mudou de endereço.
# Sem isso, ele destruiria e recriaria as 9 máquinas.
moved {
  from = docker_container.node
  to   = module.nodes.docker_container.node
}