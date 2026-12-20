data "docker_network" "lab" {
  name = "lab2-net"
}

resource "docker_image" "node" {
  name = "lab-node:22.04"

  build {
    context = "${path.module}/image"
    tag     = ["lab-node:22.04"]
  }

  # Reconstrói a imagem quando qualquer arquivo da pasta image/ mudar
  triggers = {
    dir_sha1 = sha1(join("", [for f in sort(fileset("${path.module}/image", "*")) : filesha1("${path.module}/image/${f}")]))
  }
}

resource "docker_image" "vault" {
  name         = "hashicorp/vault:${var.vault_image_tag}"
  keep_locally = true
}