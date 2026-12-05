// Executado pelo Node quando o Cypress inicia (config de ambiente).
/* global process */
import { defineConfig } from "cypress";

export default defineConfig({
  allowCypressEnv: false,

  e2e: {
    baseUrl: 'http://localhost:5173',
    // Credenciais do usuário de teste: no CI vêm de `api/ci.env` (API local
    // em memória); localmente, exporte CI_E2E_USER e CI_E2E_PASS no ambiente.
    env: {
      user: process.env.CI_E2E_USER ?? '',
      pass: process.env.CI_E2E_PASS ?? '',
    },
    setupNodeEvents() {
      // implement node event listeners here
    },
  },
});
