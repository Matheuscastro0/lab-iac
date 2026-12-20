variable "nodes" {
  description = "Mapa de máquinas: nome => papel, memória e portas publicadas"
  type = map(object({
    role       = string
    memory_mb  = optional(number, 384)
    host_ports = optional(map(number), {})
  }))
}

variable "project" {
  description = "Nome do projeto, usado nos rótulos"
  type        = string
}

variable "image_id" {
  description = "ID da imagem usada pelas máquinas"
  type        = string
}

variable "network_name" {
  description = "Rede Docker onde as máquinas serão conectadas"
  type        = string
}

variable "authorized_key" {
  description = "Chave pública SSH autorizada nas máquinas"
  type        = string
}