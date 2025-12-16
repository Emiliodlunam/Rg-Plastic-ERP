# ==============================================
# Dockerfile Multi-stage para RG Plastic ERP
# ==============================================

# --- Stage 1: Build Frontend ---
FROM node:18-alpine AS frontend-builder

WORKDIR /app/frontend

# Copiar archivos de dependencias
COPY rg-plastic-frontend/package*.json ./

# Instalar dependencias
RUN npm ci --only=production

# Copiar código fuente
COPY rg-plastic-frontend/ ./

# Build de producción
RUN npm run build

# --- Stage 2: Backend + Serve Frontend ---
FROM node:18-alpine AS production

# Instalar dumb-init para manejo correcto de señales
RUN apk add --no-cache dumb-init

# Crear usuario no-root para seguridad
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

WORKDIR /app

# Copiar package.json del backend
COPY rg-plastic-api/package*.json ./

# Instalar solo dependencias de producción
RUN npm ci --only=production && npm cache clean --force

# Copiar código del backend
COPY rg-plastic-api/src ./src
COPY rg-plastic-api/server.js ./

# Copiar build del frontend
COPY --from=frontend-builder /app/frontend/build ./public

# Cambiar ownership
RUN chown -R nodejs:nodejs /app

# Usar usuario no-root
USER nodejs

# Variables de entorno
ENV NODE_ENV=production
ENV PORT=3001

# Puerto expuesto
EXPOSE 3001

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD node -e "require('http').get('http://localhost:3001/api/health', (r) => { if(r.statusCode !== 200) throw new Error(); })"

# Usar dumb-init como entrypoint
ENTRYPOINT ["dumb-init", "--"]

# Comando para iniciar
CMD ["node", "server.js"]
