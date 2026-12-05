#!/usr/bin/env bash
# Prepara o ambiente E2E do CI e executa o dev server do Vite.
#
# Sobe a API do DevLinks localmente: checkouta o repositório devlinks-api na
# pasta `api/`, sobe um MongoDB em memória + usuário de teste
# (`scripts/seed-ci.mjs` do repositório da API) e o servidor Express usando o
# MONGO_URL gerado. Assim o Cypress roda contra o próprio código em teste, sem
# depender da instância pública no Render.
set -euo pipefail

RAIZ="$(pwd)"
API_DIR="$RAIZ/api"

cd "$API_DIR"
# --legacy-peer-deps: o ci do devlinks-api usa npm ci estrito e o par
# cloudinary@2 + multer-storage-cloudinary@4 (peer ^1.21.0, nunca atualizado
# pelo mantenedor) nao resolve sob o npm moderno. Com o flag, o `npm ci`
# instala exatamente o lockfile e nao recomputa peers — que e o que o runner
# do GitHub ja fazia por acaso, do jeito fragil.
npm ci --no-audit --no-fund --legacy-peer-deps

# 1. MongoDB em memória + seed (mantém o processo vivo e grava api/ci.env)
NODE_ENV=test nohup node scripts/seed-ci.mjs > "$RAIZ/ci-seed.log" 2>&1 &
SEED_PID=$!

# Aguarda o arquivo de variáveis (mongod inicializado + usuário criado).
for _ in $(seq 1 180); do
  [ -f "$API_DIR/ci.env" ] && break
  if ! kill -0 "$SEED_PID" 2>/dev/null; then
    echo "Processo do seed encerrou antes de terminar:"
    cat "$RAIZ/ci-seed.log" || true
    exit 1
  fi
  sleep 1
done
if [ ! -f "$API_DIR/ci.env" ]; then
  echo "Seed não gerou $API_DIR/ci.env em 3 minutos:"
  cat "$RAIZ/ci-seed.log" || true
  exit 1
fi

set -a
# shellcheck disable=SC1091
source "$API_DIR/ci.env"
set +a

# 2. Express API (NODE_ENV=test pula o rate limit, ver src/routes.js da API)
NODE_ENV=test nohup node index.js > "$RAIZ/ci-api.log" 2>&1 &

# 3. Vite dev no primeiro plano (o action aguarda o wait-on e encerra todos os
#    processos quando o Cypress termina)
cd "$RAIZ"
exec npm run dev
