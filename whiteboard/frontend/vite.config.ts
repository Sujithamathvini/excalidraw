import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

// When running inside GitHub Codespaces, the page is opened through a URL like
// https://<codespace-name>-5173.app.github.dev. Vite blocks unknown hostnames by default,
// so allow exactly this codespace's own address (and nothing else).
const codespaceHost = process.env.CODESPACE_NAME
  ? `${process.env.CODESPACE_NAME}-5173.${process.env.GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN ?? 'app.github.dev'}`
  : undefined

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    allowedHosts: codespaceHost ? [codespaceHost] : [],
    // In development, forward every /api/... request to Spring Boot.
    // The browser only ever talks to port 5173, so there are no CORS errors.
    proxy: {
      '/api': 'http://localhost:8080',
    },
  },
})
