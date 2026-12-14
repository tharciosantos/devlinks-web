# AGENTS.md — DevLinks Web

## Visão Geral

- SPA frontend do DevLinks em React 19, Vite 8, Tailwind CSS 4 (`@theme` em `src/index.css`), TanStack React Query 5, Axios (`src/services/api.js`), React Router 7 e Cypress 15 (E2E).
- API em repositório separado (`tharciosantos/devlinks-api`).
- **Sem testes unitários nem script `npm test`** — apenas E2E com Cypress. Deploy é nativo via Vercel (o workflow `cypress.yml` roda apenas lint/E2E, não deploy).

## Comandos de Validação

Rodar antes de commitar/abrir PR:

```bash
npm run build   # Build de produção (Vite)
npm run lint    # ESLint (flat config)
```

- Dev: `npm run dev` (teste manual obrigatório para UI/fluxos).
- E2E: `npx cypress run` (obrigatório quando tocar login, cadastro, links ou perfil público `/p/:id` e `/p/:username`; depende da API rodando).

## Guardrails Críticos

- **Design System (Terminal Developer):** tema fixo escuro (sem toggle), fonte JetBrains Mono, cantos retos (`border-radius: 0`, sem `rounded-*`). Cores sempre via CSS variables (`style={{ ... }}` com `--color-*` de `src/index.css`) — **nunca** usar classes Tailwind de cor (`bg-green-500`, etc.).
- **Tailwind v4:** configuração exclusivamente em `src/index.css` (`@theme`). **Nunca criar `tailwind.config.js`.**
- **Rotas públicas:** `/p/:id` (`PerfilPublico.jsx`) e `/p/:username` (`PublicProfile.jsx`) usam `fetch()` direto com `VITE_API_URL` (não Axios) e são intencionalmente separadas — não misturar sem escopo explícito.
- **Autenticação:** JWT em `localStorage` (`meu_token_vip`); sem refresh token (não implementar fora de escopo); nunca logar o token. Mudanças em `RotaPrivada.jsx` ou `src/services/api.js` são de alto impacto.
- **Escopo:** o projeto não tem biblioteca de componentes compartilhados (`Button`, `Input`, `Card`) — não refatorar tudo sem pedido explícito. Comentários e textos de UI em português (BR).
- **Config & Git:** não alterar configs (Vite, ESLint, `vercel.json`) ou dependências sem autorização; nunca commitar direto na `main` nem usar `--force`.

## Referências Sob Demanda

Leia apenas quando a tarefa exigir:

- Tokens visuais e CSS variables: `src/index.css`
- Fluxo Git, Conventional Commits e template de PR: `.agents/skills/git-pr-workflow/SKILL.md`