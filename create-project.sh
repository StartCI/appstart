#!/usr/bin/env bash
#
# create-project.sh — Bootstrap de um novo projeto a partir deste template.
#
# Clona o template (CodeIgniter 4 + Nuxt + DDEV com nginx roteando
# /api -> CodeIgniter e o resto -> Nuxt), reconfigura o DDEV para o
# novo projeto e instala as dependências.
#
# Uso:
#   ./create-project.sh <diretorio-novo-projeto> [opções]
#
# Opções:
#   --repo <url>       Repositório do template
#                      (padrão: https://github.com/StartCI/appstart.git)
#   --php <versão>     Versão do PHP (padrão: 8.4)
#   --name <nome>      Nome do projeto DDEV (padrão: nome do diretório)
#   --keep-git         Mantém o .git do template (padrão: começa histórico novo)
#   -h | --help        Mostra esta ajuda
#
# Exemplo:
#   ./create-project.sh ~/meu-projeto
#   ./create-project.sh ~/meu-projeto --php 8.4 --name meuproj
#
set -euo pipefail

REPO="https://github.com/StartCI/appstart.git"
PHP_VERSION="8.4"
PROJECT_NAME=""
KEEP_GIT=false

usage() { sed -n '2,20p' "$0"; exit 0; }

while [[ $# -gt 0 ]]; do
    case "$1" in
        --repo)     REPO="$2"; shift 2 ;;
        --php)      PHP_VERSION="$2"; shift 2 ;;
        --name)     PROJECT_NAME="$2"; shift 2 ;;
        --keep-git) KEEP_GIT=true; shift ;;
        -h|--help)  usage ;;
        *)          TARGET_DIR="$1"; shift ;;
    esac
done

TARGET_DIR="${TARGET_DIR:-}"
if [[ -z "$TARGET_DIR" ]]; then
    echo "Erro: informe o diretório do novo projeto." >&2
    echo "Uso: ./create-project.sh <diretorio-novo-projeto> [opções]" >&2
    exit 1
fi

PROJECT_NAME="${PROJECT_NAME:-$(basename "$TARGET_DIR")}"

echo "==> Clonando template de $REPO em $TARGET_DIR ..."
git clone --depth 1 "$REPO" "$TARGET_DIR"
cd "$TARGET_DIR"

if [[ "$KEEP_GIT" == false ]]; then
    echo "==> Iniciando histórico git novo ..."
    rm -rf .git
    git init -q
    git add -A
    git commit -qm "chore: bootstrap from template"
fi

echo "==> Configurando DDEV (projeto: $PROJECT_NAME, PHP $PHP_VERSION) ..."
ddev config --auto \
    --project-name="$PROJECT_NAME" \
    --project-type=php \
    --docroot=. \
    --webserver-type=nginx-fpm \
    --php-version="$PHP_VERSION" \
    --database=mariadb:12.3 \
    --nodejs-version=24

echo "==> Subindo o projeto (nginx + CodeIgniter + daemon do Nuxt) ..."
ddev start

echo "==> Instalando dependências do CodeIgniter (composer) ..."
COMPOSER_FLAGS=()
# PHP >= 8.6 ainda não é suportado por algumas dependências do lockfile
if [[ "$PHP_VERSION" == 8.6 || "$PHP_VERSION" == 8.7 || "$PHP_VERSION" == 8.*.9* ]]; then
    COMPOSER_FLAGS=(--ignore-platform-req=php)
fi
ddev composer install --no-interaction "${COMPOSER_FLAGS[@]+"${COMPOSER_FLAGS[@]}"}"

echo "==> Instalando dependências do Nuxt (npm) ..."
ddev exec "cd /var/www/html/nuxt && npm install"

# O daemon do Nuxt falha no primeiro start (node_modules ainda não existia);
# após o npm install, reiniciamos o processo.
echo "==> Reiniciando o daemon do Nuxt ..."
ddev exec "supervisorctl restart webextradaemons:nuxt" || \
    echo "Aviso: reinicie manualmente com 'ddev exec supervisorctl restart webextradaemons:nuxt'"

URL="https://$PROJECT_NAME.ddev.site"

echo ""
echo "Pronto! Projeto '$PROJECT_NAME' criado em $TARGET_DIR"
echo "  App (Nuxt):         ${URL:-https://$PROJECT_NAME.ddev.site}"
echo "  API (CodeIgniter):  ${URL:-https://$PROJECT_NAME.ddev.site}/api"
echo ""
echo "Comandos úteis:"
echo "  ddev start | ddev stop | ddev restart"
echo "  ddev logs -s web          # logs do nginx/php"
echo "  ddev exec supervisorctl status webextradaemons:nuxt"
