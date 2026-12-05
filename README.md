# CodeIgniter 4 Application Starter

## Criando um novo projeto a partir deste template (boiler)

Este repositório é um template de projeto: **CodeIgniter 4 (API em `/api`) + Nuxt (front-end) + DDEV**
com nginx roteando `/api/*` para o CodeIgniter e todo o restante para o Nuxt.

### Opção 1: degit (recomendada)

O [degit](https://github.com/Rich-Harris/degit) baixa o snapshot do template
**sem o histórico git** — rápido e sem instalar nada globalmente:

```bash
npx degit StartCI/appstart meu-projeto
# ou, com Bun:
bunx degit StartCI/appstart meu-projeto
# ou, com o fork mantido do degit:
bunx tiged StartCI/appstart meu-projeto
```

Depois, inicialize o git e prepare o DDEV:

```bash
cd meu-projeto

git init && git add -A && git commit -m "chore: bootstrap from template"

ddev config --auto \
    --project-name=meu-projeto \
    --project-type=php \
    --docroot=. \
    --webserver-type=nginx-fpm \
    --php-version=8.4 \
    --database=mariadb:12.3 \
    --nodejs-version=24

ddev start
ddev composer install --no-interaction
ddev exec "cd /var/www/html/nuxt && npm install"

# O daemon do Nuxt falha no primeiro start (node_modules ainda não existia);
# após o npm install, reinicie o processo:
ddev exec "supervisorctl restart webextradaemons:nuxt"
```

Pronto:

- **App (Nuxt):** <https://meu-projeto.ddev.site>
- **API (CodeIgniter):** <https://meu-projeto.ddev.site/api>

> [!NOTE]
> Se usar PHP 8.6, instale as dependências com
> `ddev composer install --ignore-platform-req=php` — algumas dependências do
> lockfile ainda não declaram suporte ao 8.6.

### Opção 2: script automatizado

O template inclui o `create-project.sh`, que executa todo o fluxo acima
(clone, git novo, `ddev config`, `ddev start`, composer e npm) em um comando:

```bash
./create-project.sh ~/meu-projeto
```

### Opção 3: bun create (nativo do Bun)

```bash
bun create StartCI/appstart meu-projeto
```

Baixa o template, inicia o git e roda `bun install` automaticamente.
Os passos do DDEV (`ddev config`, `ddev start`, installs) continuam manuais,
conforme a Opção 1.

### Alternativas ao degit

| Ferramenta | Comando | Observação |
|---|---|---|
| tiged | `bunx tiged StartCI/appstart dir` | Fork mantido do degit, mesma sintaxe |
| giget | `npx giget gh:StartCI/appstart dir` | Usado pelo ecossistema Nuxt/Astro |
| GitHub Template | `gh repo create dir --template StartCI/appstart --clone` | Cria o repo novo no GitHub com remote pronto |

## What is CodeIgniter?

CodeIgniter is a PHP full-stack web framework that is light, fast, flexible and secure.
More information can be found at the [official site](https://codeigniter.com).

This repository holds a composer-installable app starter.
It has been built from the
[development repository](https://github.com/codeigniter4/CodeIgniter4).

More information about the plans for version 4 can be found in [CodeIgniter 4](https://forum.codeigniter.com/forumdisplay.php?fid=28) on the forums.

You can read the [user guide](https://codeigniter.com/user_guide/)
corresponding to the latest version of the framework.

## Installation & updates

`composer create-project codeigniter4/appstarter` then `composer update` whenever
there is a new release of the framework.

When updating, check the release notes to see if there are any changes you might need to apply
to your `app` folder. The affected files can be copied or merged from
`vendor/codeigniter4/framework/app`.

## Setup

Copy `env` to `.env` and tailor for your app, specifically the baseURL
and any database settings.

## Important Change with index.php

`index.php` is no longer in the root of the project! It has been moved inside the *public* folder,
for better security and separation of components.

This means that you should configure your web server to "point" to your project's *public* folder, and
not to the project root. A better practice would be to configure a virtual host to point there. A poor practice would be to point your web server to the project root and expect to enter *public/...*, as the rest of your logic and the
framework are exposed.

**Please** read the user guide for a better explanation of how CI4 works!

## Repository Management

We use GitHub issues, in our main repository, to track **BUGS** and to track approved **DEVELOPMENT** work packages.
We use our [forum](http://forum.codeigniter.com) to provide SUPPORT and to discuss
FEATURE REQUESTS.

This repository is a "distribution" one, built by our release preparation script.
Problems with it can be raised on our forum, or as issues in the main repository.

## Server Requirements

PHP version 8.1 or higher is required, with the following extensions installed:

- [intl](http://php.net/manual/en/intl.requirements.php)
- [mbstring](http://php.net/manual/en/mbstring.installation.php)

> [!WARNING]
> - The end of life date for PHP 7.4 was November 28, 2022.
> - The end of life date for PHP 8.0 was November 26, 2023.
> - If you are still using PHP 7.4 or 8.0, you should upgrade immediately.
> - The end of life date for PHP 8.1 will be December 31, 2025.

Additionally, make sure that the following extensions are enabled in your PHP:

- json (enabled by default - don't turn it off)
- [mysqlnd](http://php.net/manual/en/mysqlnd.install.php) if you plan to use MySQL
- [libcurl](http://php.net/manual/en/curl.requirements.php) if you plan to use the HTTP\CURLRequest library
