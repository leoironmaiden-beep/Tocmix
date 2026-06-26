# =============================================================================
# Fiscal Tocmix — Dockerfile de Produção (multi-stage)
# Funciona em qualquer VPS/container host com Docker instalado.
# Imagem final: ~350MB, Node 22 Alpine, rodando Next.js standalone.
# =============================================================================

# ── Stage 1: Dependências ──
FROM node:22-alpine AS deps
WORKDIR /app

# Instala apenas o necessário para build nativo (prisma + sharp)
RUN apk add --no-cache libc6-compat openssl

# Copia manifests
COPY package.json bun.lock* package-lock.json* ./
COPY prisma ./prisma

# Instala dependências (usa npm por compatibilidade universal)
RUN npm ci --include=dev || npm install

# Gera o cliente Prisma
RUN npx prisma generate

# ── Stage 2: Build ──
FROM node:22-alpine AS builder
WORKDIR /app
RUN apk add --no-cache libc6-compat openssl

COPY --from=deps /app/node_modules ./node_modules
COPY --from=deps /app/package.json ./package.json
COPY . .

# Variáveis de build (Next.js precisa delas em build time)
ENV NEXT_TELEMETRY_DISABLED=1
ENV DATABASE_URL="file:/app/db/custom.db"
ENV NODE_ENV=production

# Build de produção
RUN npx next build

# Copia assets estáticos para o standalone
RUN cp -r .next/static .next/standalone/.next/ && \
    cp -r public .next/standalone/

# ── Stage 3: Runtime (imagem final enxuta) ──
FROM node:22-alpine AS runner
WORKDIR /app

RUN apk add --no-cache libc6-compat openssl
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 nextjs

# Copia apenas o necessário para rodar
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone/.next/static ./.next/static
COPY --from=builder --chown=nextjs:nodejs /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/prisma ./prisma
COPY --from=builder --chown=nextjs:nodejs /app/node_modules/.prisma ./node_modules/.prisma
COPY --from=builder --chown=nextjs:nodejs /app/node_modules/@prisma ./node_modules/@prisma

# Cria diretório do banco SQLite com permissões corretas
RUN mkdir -p /app/db && chown -R nextjs:nodejs /app/db

USER nextjs

EXPOSE 3000
ENV PORT=3000
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV HOSTNAME=0.0.0.0

# Healthcheck
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:3000/api/health/live || exit 1

CMD ["node", "server.js"]
