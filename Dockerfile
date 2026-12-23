# ---------- Etapa 1: instalar dependencias ----------
FROM node:24-slim AS deps
WORKDIR /app
COPY package*.json ./
# Todas las dependencias, también las de desarrollo: se necesitan para compilar
RUN npm ci

# ---------- Etapa 2: compilar ----------
FROM node:24-slim AS builder
WORKDIR /app
# Trae las dependencias de la etapa anterior
COPY --from=deps /app/node_modules ./node_modules
# Copia el código, menos lo que diga .dockerignore
COPY . .
# No mandar estadísticas anónimas a Next.js durante el build
ENV NEXT_TELEMETRY_DISABLED=1
# Con output: "standalone", esto genera .next/standalone
RUN npm run build

# ---------- Etapa 3: imagen final (la única que llega al servidor) ----------
FROM node:24-slim AS runner
WORKDIR /app

ENV NODE_ENV=production
ENV PORT=3000
# Escuchar en todas las direcciones del contenedor
ENV HOSTNAME=0.0.0.0

# .next con dueño "node", para que la app pueda guardar ahí la caché de imágenes
RUN mkdir .next && chown node:node .next

# Imágenes, videos e íconos
COPY --from=builder --chown=node:node /app/public ./public
# El server.js mínimo con sus dependencias
COPY --from=builder --chown=node:node /app/.next/standalone ./
# El CSS y el JavaScript que descarga el navegador
COPY --from=builder --chown=node:node /app/.next/static ./.next/static

# Correr como el usuario "node", no como root
USER node

EXPOSE 3000

# Ya no es "npm start": se arranca el server.js mínimo
CMD ["node", "server.js"]