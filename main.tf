terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

provider "docker" {}

# Baixa a imagem base com SSH pré-configurado (user: root / pass: root)
resource "docker_image" "ubuntu_ssh" {
  name = "rastasheep/ubuntu-sshd:18.04"
}

# Provisiona o contêiner simulando um servidor web
resource "docker_container" "web_server" {
  name  = "servidor-web-01"
  image = docker_image.ubuntu_ssh.image_id

  ports {
    internal = 22
    external = 2222
  }

  ports {
    internal = 80
    external = 8080
  }
}

output "container_id" {
  description = "ID do servidor provisionado"
  value       = docker_container.web_server.id
}