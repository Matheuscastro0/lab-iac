locals {
  roles = sort(distinct([for n in values(var.nodes) : n.role]))

  ansible_inventory = {
    all = {
      vars = {
        ansible_user                 = "root"
        ansible_ssh_private_key_file = local_sensitive_file.private_key.filename
        ansible_python_interpreter   = "/usr/bin/python3"
        ansible_ssh_common_args      = "-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
      }
      children = {
        for r in local.roles : r => {
          hosts = { for name, n in var.nodes : name => {} if n.role == r }
        }
      }
    }
  }
}

# Inventário do Ansible gerado a partir do mesmo mapa var.nodes
resource "local_file" "inventory" {
  filename = "${path.module}/../ansible/inventory.yml"
  content  = yamlencode(local.ansible_inventory)
}

# Permite digitar "ssh web-01" no terminal do laboratório
resource "local_file" "ssh_config" {
  filename        = "${path.module}/../ansible/.keys/config"
  file_permission = "0600"
  content = templatefile("${path.module}/templates/ssh_config.tftpl", {
    nodes = keys(var.nodes)
    key   = local_sensitive_file.private_key.filename
  })
}