variable "project" {
  description = "Prefixo usado em rótulos e nomes de segredos"
  type        = string
  default     = "lab2"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,15}$", var.project))
    error_message = "O projeto deve ter de 2 a 16 caracteres: minúsculas, números e hífen, começando por letra."
  }
}

variable "nodes" {
  description = "Máquinas Ubuntu do laboratório. A chave do mapa é o nome do container."
  type = map(object({
    role       = string
    memory_mb  = optional(number, 384)
    host_ports = optional(map(number), {})
  }))

  default = {
    "bastion-01" = { role = "bastion" }
    "lb-01"      = { role = "lb", host_ports = { "80" = 8081, "8404" = 8404 } }
    "web-01"     = { role = "web" }
    "web-02"     = { role = "web" }
    "web-03"     = { role = "web" }
    "db-01"      = { role = "db", memory_mb = 768 }
    "cache-01"   = { role = "cache" }
    "mon-01"     = { role = "mon", memory_mb = 768, host_ports = { "9090" = 9090 } }
    "bkp-01"     = { role = "bkp" }
  }

  validation {
    condition     = alltrue([for n in values(var.nodes) : contains(["bastion", "lb", "web", "db", "cache", "mon", "bkp"], n.role)])
    error_message = "Papel inválido. Use: bastion, lb, web, db, cache, mon ou bkp."
  }

  validation {
    condition     = length(var.nodes) <= 12
    error_message = "Este laboratório aceita no máximo 12 máquinas, para caber na memória do notebook."
  }
}

variable "vault_token" {
  description = "Token do Vault em modo dev. Um token fixo assim jamais deve ser usado em produção."
  type        = string
  default     = "root"
  sensitive   = true
}

variable "vault_image_tag" {
  description = "Versão da imagem do Vault"
  type        = string
  default     = "1.17"
}