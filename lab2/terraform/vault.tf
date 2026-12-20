locals {
  secret_names = toset(["db", "redis", "backup"])
}

resource "docker_container" "vault" {
  name  = "vault-01"
  image = docker_image.vault.image_id
  init  = true
  env = [
    "VAULT_DEV_ROOT_TOKEN_ID=${var.vault_token}",
    "VAULT_ADDR=http://127.0.0.1:8200",
    "VAULT_DEV_LISTEN_ADDRESS=0.0.0.0:8200",
  ]

  capabilities {
    add = ["IPC_LOCK"]
  }

  networks_advanced {
    name = data.docker_network.lab.name
  }

  ports {
    internal = 8200
    external = 8200
    ip       = "127.0.0.1"
  }

  # O apply só avança quando o Vault estiver pronto para receber segredos
  healthcheck {
    test     = ["CMD", "vault", "status"]
    interval = "2s"
    timeout  = "3s"
    retries  = 20
  }

  wait         = true
  wait_timeout = 90
}

resource "random_password" "svc" {
  for_each = local.secret_names

  length  = 24
  special = false
}

resource "vault_kv_secret_v2" "svc" {
  for_each = local.secret_names

  mount = "secret"
  name  = "${var.project}/${each.key}"
  data_json = jsonencode({
    password = random_password.svc[each.key].result
  })

  depends_on = [docker_container.vault]
}