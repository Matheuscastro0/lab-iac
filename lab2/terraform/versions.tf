terraform {
  required_version = ">= 1.9.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    vault = {
      source  = "hashicorp/vault"
      version = "~> 4.0"
    }
  }
}

provider "docker" {}

# O Vault só existe depois do apply, por isso o provider não consulta a versão
# nem cria token filho na inicialização.
provider "vault" {
  address                = "http://vault-01:8200"
  token                  = var.vault_token
  skip_child_token       = true
  skip_get_vault_version = true
}