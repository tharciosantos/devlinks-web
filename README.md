# DevLinks Web

**SPA de perfis e links** — cadastro, login e um dashboard para gerenciar uma página pública pessoal. React 19, Vite 8, TanStack Query, React Router e Tailwind CSS 4, consumindo a [DevLinks API](https://github.com/tharciosantos/devlinks-api).

[![Pipeline E2E](https://github.com/tharciosantos/devlinks-web/actions/workflows/cypress.yml/badge.svg)](https://github.com/tharciosantos/devlinks-web/actions/workflows/cypress.yml)
[![React 19](https://img.shields.io/badge/React-19-61dafb)](https://react.dev)
[![Vite 8](https://img.shields.io/badge/Vite-8-646cff)](https://vite.dev)
[![Cypress](https://img.shields.io/badge/E2E-Cypress-17202C)](https://www.cypress.io)

Um desenvolvedor quer uma página só com seus links — GitHub, LinkedIn, portfólio — e um avatar, sem depender de Linktree. A DevLinks Web é a interface: login, dashboard com upload de foto e CRUD de links, e uma página pública que qualquer pessoa abre digitando o id do usuário na URL.

**Projeto pessoal de portfólio**, com deploy ativo na Vercel e consumindo a API em produção.

---

## Demonstração

| | |
|---|---|
| **Aplicação** | [devlinks-web-api.vercel.app](https://devlinks-web-api.vercel.app/) |
| **API** | [minha-api-lih7.onrender.com](https://minha-api-lih7.onrender.com) ([repo](https://github.com/tharciosantos/devlinks-api)) |

Na tela de login há um botão **"Acesso Rápido de Demonstração (1-Clique)"** que entra numa conta com links já cadastrados.

> **Primeiro acesso** — Após 15 minutos sem uso, o Render pode suspender a API. Aguarde de 20 a 30 segundos para a primeira resposta.

Para testar a API diretamente, siga o [roteiro de cadastro e autenticação](https://github.com/tharciosantos/devlinks-api#rotas-de-api) com uma conta própria.

### Como a interface acompanha as alterações

O painel busca o perfil na API REST com TanStack Query. Quando a API confirma uma alteração de avatar, profissão ou links, a interface invalida a consulta `meu-perfil`. A nova consulta atualiza a foto, a lista e o contador de links a partir da mesma resposta.

### Telas

| Dashboard — o que o dono gerencia | Perfil público — o que o visitante vê |
|---|---|
| ![Dashboard do DevLinks](./docs/tela-dashboard.PNG) | ![Perfil público do DevLinks](./docs/tela-perfil-publico.PNG) |

As duas pontas do produto: no dashboard, avatar, profissão e CRUD de links; no perfil público, só o que o visitante precisa. As telas de cadastro e login estão em [`tela-cadastro.PNG`](./docs/tela-cadastro.PNG) e [`tela-login.PNG`](./docs/tela-login.PNG).

---

## Decisões de Projeto

Escolhas que moldam a SPA — cada uma com o porquê, inclusive as limitações.

| Decisão | O que foi feito | Por quê |
|---|---|---|
| **TanStack Query como fonte de verdade do servidor** | `meu-perfil` é uma `useQuery`; upload, link e profissão são `useMutation` que invalidam a mesma chave no sucesso | Sem invalidação, a tela mostrava o dado antigo depois do upload — o usuário trocava a foto e continuava vendo a anterior. Invalidar a `queryKey` faz uma única fonte atualizar a interface toda: avatar, lista e contador de links |
| **Axios interceptando o JWT** | O request interceptor lê o token e injeta `Authorization: Bearer`; o response interceptor transforma `data.message` em toast | Cada página chamando o token à mão é uma chance de esquecer numa rota nova. O interceptor garante que nenhuma chamada autenticada saia sem token, e centraliza o erro numa mensagem só |
| **Guarda de rota só pela presença do token** | `RotaPrivada` redireciona para `/` se não há token no `localStorage` | O front não consegue validar um JWT — quem valida é a API. A guarda evita abrir uma tela que já nasceria vazia; o 401 da API é a barreira real. A limitação está declarada: com token expirado, a tela abre e o erro aparece na primeira consulta |
| **Validação de URL no cliente antes de enviar** | `urlSegura()` aceita apenas `http:` e `https:`; `new URL()` barra o resto | O `<a href>` da página pública renderiza o link como está. Sem filtro, um `javascript:` salvo na API viraria XSS quando alguém abrisse o perfil. A API também valida, mas aqui é a barreira que protege quem abre a página |
| **Dois componentes de perfil reaproveitando a view** | `/p/:id` (`PerfilPublico`) busca com TanStack Query; `/p/:username` (`PublicProfile`) com `useState`/`useEffect`. Os dois renderizam o mesmo `PerfilPublicoView` | A `:id` é a rota que o dashboard compartilha e, por vir primeiro em `src/App.jsx` com o mesmo padrão de segmento, captura todas as URLs `/p/*`. A `:username` ficou preservada de uma exploração de URLs amigáveis — é código legado inalcançável na prática, com consolidação em aberto |

---

## Funcionalidades

### Autenticação

- **Cadastro** com nome, e-mail e senha validados pela API.
- **Login** com e-mail e senha, mais o botão de **demonstração em 1 clique**.
- **Token no `localStorage`** (`meu_token_vip`), injetado pelo interceptor do Axios.
- **Logout** removendo o token e voltando ao login.
- **Rota privada** para `/dashboard`, condicionada à presença do token.

### Dashboard

- **Perfil do usuário** — nome, e-mail, avatar e links, com skeleton durante o carregamento e botão de nova tentativa em caso de erro.
- **Upload de avatar** com `FormData`; inicial do nome como fallback quando não há foto.
- **Profissão editável** — grava no `onBlur` do campo.
- **Copiar link público** pela Clipboard API, e um botão **"Ver perfil público ↗"** no topo que abre `/p/<id do usuário>` em nova aba.

### Links

- **Adição** com título e URL (validada como `http`/`https` no cliente e na API).
- **Listagem em cards**, com abertura em nova aba.
- **Exclusão** com confirmação nativa.
- **Cache invalidado** após cada mutação — a interface atualiza sem recarregar a página.

### Perfil público

- **Rota por id** (`/p/:id`) — o endereço que o botão "Ver perfil público" do dashboard abre e que o dono compartilha. Usa TanStack Query e tem estado de erro dedicado.
- **Rota por username** (`/p/:username`) — declarada após `/p/:id` em `src/App.jsx` como resquício de uma exploração de URLs amigáveis; na prática, `/p/:id` captura todas as URLs `/p/*`.
- **Visual terminal** — fonte monoespaçada, tema escuro definido por tokens em `src/index.css`, sem dependência de biblioteca de componentes.

---

## Stack

| Camada | Tecnologia |
|---|---|
| UI | React 19 |
| Build | Vite 8 |
| Rotas | React Router 7 |
| Estado do servidor | TanStack Query 5 |
| HTTP | Axios, com interceptores de token e erro |
| Estilo | Tailwind CSS 4 (`@theme` com tokens de cor) |
| Feedback | React Hot Toast |
| E2E | Cypress 16 + GitHub Actions |
| Deploy | Vercel (SPA com rewrite em `vercel.json`) |

---

## Como Executar Localmente

**Pré-requisitos:** Node.js 22+ e uma DevLinks API acessível — local ou a publicada no Render.

```bash
git clone https://github.com/tharciosantos/devlinks-web.git
cd devlinks-web
npm install
cp .env.example .env        # ou: Copy-Item .env.example .env (PowerShell)
npm run dev                 # http://localhost:5173
```

### Variáveis de ambiente

| Variável | Descrição |
|---|---|
| `VITE_API_URL` | URL base da API (`http://localhost:3000` ou `https://minha-api-lih7.onrender.com`) |
| `CI_E2E_USER` | E-mail do usuário usado nos testes E2E do Cypress (obrigatório ao rodar `cypress` localmente) |
| `CI_E2E_PASS` | Senha do usuário usado nos testes E2E do Cypress (obrigatório ao rodar `cypress` localmente) |

O Axios cai em `http://localhost:3000` quando `VITE_API_URL` não existe, mas **as páginas de perfil público leem `VITE_API_URL` direto** — sem ela, `/p/:id` e `/p/:username` não carregam. Configure sempre.

Para subir a API localmente, o passo a passo está no [README da DevLinks API](https://github.com/tharciosantos/devlinks-api#como-executar-localmente).

### Scripts

| Comando | Descrição |
|---|---|
| `npm run dev` | Vite em modo desenvolvimento |
| `npm run build` | Build de produção em `dist/` |
| `npm run preview` | Serve o build localmente |
| `npm run lint` | ESLint (flat config, com plugins de React e Cypress) |
| `npx cypress open` / `npx cypress run` | Testes E2E, com `npm run dev`, API acessível e `CI_E2E_USER`/`CI_E2E_PASS` exportadas |

---

## Qualidade

O CI (`.github/workflows/cypress.yml`) roda a suíte E2E no Ubuntu a cada push e PR para a `main`: faz checkout de `tharciosantos/devlinks-api`, sobe via `scripts/ci-local.sh` um MongoDB em memória com usuário de seed + Express local (`http://localhost:3000`) e o Vite (`http://localhost:5173`), injeta `CI_E2E_USER` e `CI_E2E_PASS` no Cypress (sem depender da instância pública no Render) e guarda screenshots quando algo falha.

A suíte tem **2 testes** em `cypress/e2e/login.cy.js`:

1. Login e chegada ao dashboard, com as chamadas de API interceptadas e o status conferido.
2. Adicionar um link e excluí-lo em seguida, com limpeza do dado ao final.

**Lacunas declaradas:**

- **Não cobre** cadastro, login inválido, upload de avatar, logout nem o perfil público.
- **Sem testes de componente nem unitários** — o que existe é a suíte E2E.
- **Execução local do Cypress** exige uma instância da API acessível e as variáveis `CI_E2E_USER` e `CI_E2E_PASS` exportadas no ambiente.

---

## Estrutura

<details>
<summary><strong>Árvore de pastas</strong></summary>

```text
devlinks-web/
├── public/                # favicon.ico e og-image.png (Open Graph)
├── src/
│   ├── pages/             # Login, Cadastro, Dashboard, PerfilPublico
│   ├── components/        # RotaPrivada, PerfilPublicoView, PublicProfile, SkeletonDashboard
│   ├── services/api.js    # Instância Axios + interceptores
│   ├── App.jsx            # Rotas + Toaster
│   ├── main.jsx           # React, QueryClient e StrictMode
│   └── index.css          # Tailwind 4 e tokens de tema
├── cypress/e2e/           # Suíte E2E
├── scripts/               # ci-local.sh (API local + Mongo em memória para o CI)
├── docs/                  # Capturas usadas neste README
├── .github/workflows/     # Pipeline de Cypress
├── .env.example           # Exemplo de variáveis de ambiente
├── cypress.config.js      # Configuração E2E e env do Cypress
├── eslint.config.js       # ESLint (flat config)
├── vercel.json            # Rewrite da SPA
└── vite.config.js
```

</details>

---

## Próximos passos

- Ampliar a suíte E2E para cadastro, falha de login, avatar, logout e perfil público.
- Tratar sessão expirada: ao receber `401`, limpar o token e voltar ao login.
- Consolidar as duas rotas de perfil público numa implementação.
- Adicionar scripts de Cypress ao `package.json`.

---

## Autor

**Tharcio Santos** — [GitHub](https://github.com/tharciosantos) · [LinkedIn](https://www.linkedin.com/in/tharcio-santos-dev/) · [Portfólio](https://tharcio-portfolio.vercel.app/)
