locals {
  common_labels = {
    project    = var.project
    managed_by = "terraform"
  }
}

resource "docker_container" "node" {
  for_each = var.nodes

  name     = each.key
  hostname = each.key
  image    = var.image_id
  init     = true
  memory   = each.value.memory_mb
  env      = ["AUTHORIZED_KEY=${var.authorized_key}"]

  networks_advanced {
    name = var.network_name
  }

  dynamic "ports" {
    for_each = each.value.host_ports
    content {
      internal = tonumber(ports.key)
      external = ports.value
      ip       = "127.0.0.1"
    }
  }

  dynamic "labels" {
    for_each = merge(local.common_labels, { role = each.value.role })
    content {
      label = labels.key
      value = labels.value
    }
  }

  lifecycle {
    precondition {
      condition     = !contains(keys(var.nodes), "vault-01")
      error_message = "O nome vault-01 é reservado para o container do Vault."
    }

    postcondition {
      condition     = self.memory >= 128
      error_message = "Cada máquina precisa de pelo menos 128 MB."
    }
  }
}