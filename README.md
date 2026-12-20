# Laboratório IaC: Terraform e Ansible

Este laboratório usa Terraform para criar um contêiner Docker e Ansible para instalar e configurar o Nginx dentro dele.

O **Lab 1** continua sendo a introdução de um único servidor. O **Lab 2**, na pasta `lab2/`, amplia a prática para uma mini produção com nove nós e um Vault, conectados à rede Docker `lab2-net` já criada pelo workbench.

## Pré-requisitos

- Docker em execução e acessível ao Terraform.
- Terraform instalado.
- Ansible instalado no ambiente de onde o playbook será executado.
- Para o Lab 2 com o workbench do curso, inicie o pacote `iac-lab-tutor` primeiro: ele fornece o terminal Linux, o socket do Docker e a rede existente `lab2-net`.

## Acrescentar o Lab 2 a uma cópia existente do Lab 1

O Lab 2 fica na pasta `lab2/`; os arquivos do Lab1 (`main.tf`, `hosts.ini` e `configurar_web.yml`) continuam na raiz.

1. Faça uma cópia de segurança da pasta do Lab1.
2. Baixe o ZIP da branch `main` deste repositório pelo botão **Code > Download ZIP**.
3. Extraia o ZIP em uma pasta temporária. O GitHub normalmente cria uma pasta chamada `lab-iac-main`.
4. Copie **o conteúdo de `lab-iac-main`** para a pasta existente que já contém o `main.tf` do Lab1. Mescle as pastas; não coloque `lab-iac-main` dentro da pasta do projeto.
5. Mantenha os arquivos do Lab1. O conteúdo novo `lab2/` é adicionado ao lado deles. Se você personalizou arquivos existentes, compare o conteúdo antes de aceitar a substituição.
6. Para executar o Lab2 pelo workbench, extraia/atualize também o pacote do tutorial conforme as instruções do README local e inicie-o com `iniciar.bat`. Não é necessário criar ou alterar manualmente a rede `lab2-net`.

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

## Lab 2: mini produção

O Lab 2 pratica Terraform com módulos, `for_each`, variáveis, validações, state e segredos; e Ansible com roles, inventário gerado, atualização gradual e idempotência. O ambiente inclui:

- Nove máquinas Ubuntu: bastion, balanceador, três servidores web, PostgreSQL, Redis, monitoramento e backup.
- Um container Vault para guardar as senhas geradas pelo Terraform. São dez containers no total.
- A rede bridge privada `lab2-net`, reutilizada pelo Terraform para comunicação entre os containers.
- HAProxy, Prometheus e Node Exporter, além de backups diários do PostgreSQL para o servidor de backup.

Inicie o workbench para que a rede `lab2-net` exista e execute os comandos abaixo no terminal Linux, que deve ter acesso ao socket do Docker:

```bash
cd /workspace/lab-iac/lab2/terraform
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
terraform apply
```

Configure os nove nós com Ansible:

```bash
cd /workspace/lab-iac/lab2/ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook -i inventory.yml site.yml
```

As páginas publicadas pelo laboratório ficam disponíveis apenas no computador local:

| Serviço | Endereço |
|---|---|
| Aplicação via HAProxy | [http://localhost:8081](http://localhost:8081) |
| Estatísticas do HAProxy | [http://localhost:8404](http://localhost:8404) |
| Prometheus | [http://localhost:9090](http://localhost:9090) |
| Vault de desenvolvimento | [http://localhost:8200](http://localhost:8200) |

O Vault usa o token de desenvolvimento `root`. Ele e as credenciais do exercício são apenas para estudo; não reutilize esses valores em produção. O state do Terraform pode conter segredos: mantenha-o local e nunca o versione. Para encerrar e remover o ambiente:

```bash
cd /workspace/lab-iac/lab2/terraform
terraform destroy
```

O Lab 2 consome mais memória e espaço em disco que o Lab 1. Em computadores com recursos limitados, execute apenas um laboratório por vez.

## Validação e limitações conhecidas

O código passou por formatação e validação do Terraform, `plan` sem `apply` e verificação sintática do Ansible. A criação real das máquinas e a execução completa dos playbooks ainda precisam ser verificadas no Docker Desktop. Como os nós Ubuntu rodam em containers sem systemd, a inicialização de serviços pode exigir ajustes; valide também o primeiro acesso ao Vault e a leitura dos segredos pelo Ansible. Trate o Lab2 como ambiente de estudo, não de produção.

## Arquivos principais

- `main.tf`: configuração do provider Docker, imagem e contêiner.
- `configurar_web.yml`: instalação e configuração do Nginx.
- `hosts.ini`: inventário Ansible para acessar o contêiner.
- `.terraform.lock.hcl`: versões e hashes dos providers selecionados pelo Terraform.
- `.github/workflows/ci.yml`: valida a formatação e configuração do Terraform e a sintaxe do playbook.

## Segurança

Este é um exercício local, não uma configuração para produção. O inventário usa `root`/`root` para SSH e o contêiner usa uma imagem antiga. Não exponha as portas do laboratório a redes públicas nem reutilize essas credenciais em outros ambientes.

O `.gitignore` exclui o diretório `.terraform/` e os arquivos de estado do Terraform. Mantenha estados e credenciais fora do Git.
