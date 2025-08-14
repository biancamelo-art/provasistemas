#!/bin/bash

# ----------------------------------------------------------
# Script: setup_infra.sh
# Objetivo: Automatizar a criação de grupos, usuários,
# diretórios e instalação de pacotes no Ubuntu Server
# ----------------------------------------------------------

# Verifica se o script está sendo executado como root
if [ "$(id -u)" -ne 0 ]; then
  echo "Este script deve ser executado como root."
  exit 1
fi

echo "Iniciando configuração da infraestrutura..."

# -------------------------------
# 1. Criação de grupos
# -------------------------------
echo "Criando grupos..."
groupadd desenvolvedores
groupadd suporte
groupadd financeiro

# -------------------------------
# 2. Criação de usuários e adição aos grupos
# -------------------------------
echo "Criando usuários..."

useradd -m -s /bin/bash ana -G desenvolvedores
useradd -m -s /bin/bash joao -G suporte
useradd -m -s /bin/bash maria -G financeiro
useradd -m -s /bin/bash admin -G desenvolvedores,suporte,financeiro

# Define senha padrão para os usuários
echo "Definindo senhas padrão..."
echo "ana:senha123" | chpasswd
echo "joao:senha123" | chpasswd
echo "maria:senha123" | chpasswd
echo "admin:senha123" | chpasswd

# -------------------------------
# 3. Criação de diretórios
# -------------------------------
echo "Criando diretórios..."
mkdir -p /infra/desenvolvimento
mkdir -p /infra/suporte
mkdir -p /infra/financeiro
mkdir -p /infra/publico

# -------------------------------
# 4. Definição de permissões
# -------------------------------
echo "Definindo permissões..."

chown root:desenvolvedores /infra/desenvolvimento
chown root:suporte /infra/suporte
chown root:financeiro /infra/financeiro

chmod 770 /infra/desenvolvimento
chmod 770 /infra/suporte
chmod 770 /infra/financeiro
chmod 777 /infra/publico

# -------------------------------
# 5. Instalação de pacotes
# -------------------------------
echo "Atualizando repositórios e instalando pacotes..."

apt update -y
apt install -y apache2 net-tools ufw

# -------------------------------
# 6. Habilita e inicia Apache
# -------------------------------
echo "Habilitando Apache no boot..."
systemctl enable apache2
systemctl start apache2

# -------------------------------
# 7. Configuração do firewall UFW
# -------------------------------
echo "Iniciando a configuração do firewall UFW..."

# Reseta o UFW para as configurações padrão
ufw reset --force

# Define as políticas padrão
ufw default deny incoming
ufw default allow outgoing

# Permite as portas 22 (SSH) e 80 (HTTP)
ufw allow 22 comment 'Permitir SSH'
ufw allow 80 comment 'Permitir HTTP'

# Habilita o UFW
ufw --force enable

echo "Configuração concluída com sucesso!"

echo "Verificando status do UFW:"
ufw status
