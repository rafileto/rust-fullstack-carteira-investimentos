# Carteira de Investimentos — Wallet Live

Projeto desenvolvido durante o desafio de código da [DIO](https://www.dio.me) "Fullstack com Rust", a partir do [repositório base](https://github.com/digitalinnovationone/rust-fullstack-carteira-investimentos) do curso.

## O que o projeto faz

Uma aplicação web para cadastrar e acompanhar ativos de investimento (nome + valor unitário). A pessoa usuária se cadastra/loga com usuário e senha, e ao acessar a página inicial vê um **dashboard** com a lista de ativos cadastrados e o **valor total da carteira**. O cadastro e a atualização de ativos são feitos por uma API protegida por uma credencial de administrador.

## Tecnologias usadas

- **Rust** + **[Axum](https://github.com/tokio-rs/axum)** — servidor web e roteamento
- **PostgreSQL** + **[SQLx](https://github.com/launchbadge/sqlx)** — persistência dos dados, com queries verificadas em tempo de compilação
- **[Askama](https://github.com/askama-rs/askama)** — templates HTML renderizados no servidor
- **JWT** (`jwt-simple`) + **cookies** (`axum-extra`) — sessão autenticada
- **`password-auth`** — hash de senhas
- **Docker Compose** — sobe o banco de dados localmente
- **`insta`** — snapshot testing dos endpoints da API

## Como executar a aplicação

Pré-requisitos: Rust, Docker e Docker Compose instalados.

```bash
# 1. Suba o banco de dados
docker compose up -d

# 2. Rode a aplicação (as migrations em ./migrations são aplicadas via sqlx)
cargo run
```

A aplicação sobe em `http://localhost:3000`. Acesse `/login` para criar sua conta (o mesmo formulário cadastra a pessoa usuária caso ela ainda não exista) e, após o login, você será redirecionado para o dashboard em `/`.

A variável `DATABASE_URL` já vem configurada em `.env` apontando para o Postgres do `compose.yml` (`postgres://postgres:postgres@localhost:5432/postgres`).

Para cadastrar ativos (rota protegida por credencial de admin fixa, definida em `src/auth/admin.rs`):

```bash
curl -X POST http://localhost:3000/api/assets \
  -H "Authorization: im-the-admin" \
  -H "Content-Type: application/json" \
  -d '{"name":"Bitcoin","unit_value":350000.50}'
```

## Melhoria implementada

O projeto base só tinha a tela de login — a página inicial (`/`) exibia apenas o texto `"Hello, {username}"`. Implementei o **dashboard da carteira**:

- Nova rota `/` passou a listar todos os ativos cadastrados (nome + valor unitário) em uma tabela, com o mesmo estilo visual (Tailwind + tema escuro) já usado na página de login.
- O **valor total da carteira** é calculado no backend somando o `unit_value` de todos os ativos e exibido em destaque no topo do dashboard.
- Estado vazio: quando não há ativos cadastrados, a página mostra uma mensagem em vez de uma tabela vazia.

Arquivos alterados/criados:
- [`templates/dashboard.html`](templates/dashboard.html) — novo template
- [`src/routes/frontend.rs`](src/routes/frontend.rs) — rota `index` passou a buscar os ativos via `Repository`, calcular o total e renderizar o novo template

Durante a implementação, o valor total somado a partir de uma lista vazia de ativos aparecia como `$ -0.00` (zero negativo) em vez de `$ 0.00` — resultado de como a soma de um iterador vazio de `f64` funciona em Rust. Troquei `Iterator::sum()` por um `fold(0.0, ...)` explícito para evitar esse zero negativo na exibição.

## Como testar sua versão

Testes automatizados (usam um banco de testes via `#[sqlx::test]`, que aplica as migrations automaticamente):

```bash
cargo test
```

Teste manual do dashboard:

```bash
docker compose up -d
cargo run

# em outro terminal, faça login (cria a conta se ainda não existir)
curl -c cookies.txt -X POST http://localhost:3000/login -d "username=voce&password=suasenha"

# cadastre um ativo
curl -X POST http://localhost:3000/api/assets \
  -H "Authorization: im-the-admin" -H "Content-Type: application/json" \
  -d '{"name":"Bitcoin","unit_value":350000.50}'

# veja o dashboard renderizado com o ativo e o valor total
curl -b cookies.txt http://localhost:3000/
```

Ou simplesmente abra `http://localhost:3000` no navegador após logar.

## O que eu aprendi

- Como extractors do Axum (`FromRequestParts`) permitem compor autenticação (`User`, `Option<User>`, `Admin`) e acesso ao banco (`Repository`) diretamente na assinatura dos handlers, sem middleware manual.
- Como o SQLx valida as queries (`query_as!`) contra o schema real do banco em tempo de compilação, o que exige um banco de dados acessível (e migrado) durante o `cargo build`.
- Um detalhe de ponto flutuante do próprio Rust: `[].iter().sum::<f64>()` retorna `-0.0`, e formatar isso com `{:.2}` imprime `-0.00` — um `fold` partindo de `0.0` evita o problema.
- Como estruturar templates Askama reaproveitando o mesmo layout visual (Tailwind via CDN) entre páginas diferentes do mesmo projeto.
