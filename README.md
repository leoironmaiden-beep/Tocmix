# Fiscal Tocmix

Sistema de consulta e gestão de documentos fiscais brasileiros.

## Deploy na Vercel

1. Crie um repositório no GitHub e suba estes arquivos
2. Importe o repositório em https://vercel.com/new
3. A Vercel detectará o Next.js automaticamente
4. Clique em **Deploy**

## Desenvolvimento Local

```bash
npm install
npm run dev    # http://localhost:3000
```

## Variáveis de Ambiente (opcional)

- `CNPJA_API_KEY` — chave da API CNPJA (sem ela, usa BrasilAPI grátis)
- `NEXTAUTH_SECRET` — gere com `openssl rand -base64 32`
- `DATABASE_URL` — padrão: `file:./db/custom.db`

## Stack

Next.js 16 · React 19 · TypeScript · Tailwind CSS 4 · shadcn/ui · Prisma · Zustand