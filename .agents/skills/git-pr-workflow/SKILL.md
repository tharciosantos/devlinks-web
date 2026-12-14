---
name: git-pr-workflow
description: GitHub Flow, Conventional Commits, and Pull Request template for DevLinks Web. Use when creating branches, committing changes, or opening a Pull Request.
---

# Git & Pull Request Workflow — DevLinks Web

## Branches e Commits

- Sempre partir da `main` atualizada (`git checkout main && git pull origin main`).
- Padrão de branch: `feat/`, `fix/`, `chore/`, `docs/`, `refactor/`, `test/` em kebab-case sem acentos.
- Nunca commitar direto na `main` nem usar `git push --force`.
- Commits atômicos em Conventional Commits: `tipo(escopo): descrição curta no imperativo (≤ 72 chars)`.

## Pull Request

- **Título:** `tipo(escopo): descrição concisa no presente (≤ 72 chars)`.
- **Sem emojis** no título, cabeçalhos ou listas.
- **Checklist:** executar `npm run build` e `npm run lint` (e `npx cypress run` se afetar auth/links/perfil público) antes de marcar `[x]`.

### Template Oficial

```markdown
## Resumo

<!-- 1 a 3 frases diretas explicando o que mudou, arquivos/rotas afetados e o impacto. -->

## Tipo de Mudança

- [ ] Feature
- [ ] Fix
- [ ] Refactor
- [ ] Docs
- [ ] Test
- [ ] Chore

## Changelog

### Features

- <!-- Verbo no presente + entrega objetiva -->

## Como Testar

1. Rode `npm run dev`.
2. Abra `<!-- rota ou página -->` e confira `<!-- comportamento esperado -->`.

## Checklist

- [ ] Build passa (`npm run build`)
- [ ] Lint passa (`npm run lint`)
- [ ] Cypress rodado (quando aplicável)
- [ ] Apenas arquivos do escopo alterados
```
