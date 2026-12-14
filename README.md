# Laboratório IaC: Terraform e Ansible

Este laboratório usa Terraform para criar um contêiner Docker e Ansible para instalar e configurar o Nginx dentro dele.

## Pré-requisitos

- Docker em execução e acessível ao Terraform.
- Terraform instalado.
- Ansible instalado no ambiente de onde o playbook será executado.

## Recursos criados

O arquivo `main.tf` cria o contêiner `servidor-web-01` usando a imagem `rastasheep/ubuntu-sshd:18.04` e publica estas portas:

| Serviço | Porta no contêiner | Porta no host |
|---|---:|---:|
| SSH | 22 | 2222 |
| HTTP | 80 | 8080 |

O playbook `configurar_web.yml` instala o Nginx e publica uma página de demonstração. Após executá-lo, acesse [http://localhost:8080](http://localhost:8080).

## Executar o laboratório

No diretório deste projeto:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Depois que o contêiner estiver em execução, rode o playbook:

```bash
ansible-playbook -i hosts.ini configurar_web.yml
```

O inventário `hosts.ini` conecta a `host.docker.internal` pela porta `2222`. Execute o Ansible em um ambiente que consiga resolver esse endereço e alcançar o Docker.

Para remover os recursos criados:

```bash
terraform destroy
```

## Arquivos principais

- `main.tf`: configuração do provider Docker, imagem e contêiner.
- `configurar_web.yml`: instalação e configuração do Nginx.
- `hosts.ini`: inventário Ansible para acessar o contêiner.
- `.terraform.lock.hcl`: versões e hashes dos providers selecionados pelo Terraform.
- `.github/workflows/ci.yml`: valida a formatação e configuração do Terraform e a sintaxe do playbook.

## Segurança

Este é um exercício local, não uma configuração para produção. O inventário usa `root`/`root` para SSH e o contêiner usa uma imagem antiga. Não exponha as portas do laboratório a redes públicas nem reutilize essas credenciais em outros ambientes.

O `.gitignore` exclui o diretório `.terraform/` e os arquivos de estado do Terraform. Mantenha estados e credenciais fora do Git.
