# ==========================================================
# Multi-Stage Production Dockerfile for Azure App Service
# CodeAlpha Internship - Azure CI/CD Pipeline
# ==========================================================

# ----------------------------------------------------------
# Stage 1: Build & Dependencies
# ----------------------------------------------------------
FROM node:20-alpine AS dependencies

WORKDIR /usr/src/app

# Install dependencies needed for native modules (if any)
RUN apk add --no-cache libc6-compat

# Copy dependency manifests
COPY package*.json ./

# Install all dependencies (including devDependencies for testing/build)
RUN npm ci

# Copy full application source
COPY . .

# Run test suite during container build verification (optional safety check)
RUN npm test

# Prune dev dependencies for lean production footprint
RUN npm prune --production

# ----------------------------------------------------------
# Stage 2: Production Runtime
# ----------------------------------------------------------
FROM node:20-alpine AS runner

WORKDIR /usr/src/app

# Security & Optimization Environment Variables
ENV NODE_ENV=production \
    PORT=8080 \
    HOST=0.0.0.0

# Install curl / wget for container healthchecks
RUN apk add --no-cache wget

# Create non-root system user and assign permissions
RUN chown -R node:node /usr/src/app

# Copy production artifacts from dependencies stage
COPY --from=dependencies --chown=node:node /usr/src/app/node_modules ./node_modules
COPY --from=dependencies --chown=node:node /usr/src/app/package*.json ./
COPY --from=dependencies --chown=node:node /usr/src/app/server.js ./server.js
COPY --from=dependencies --chown=node:node /usr/src/app/src ./src

# Switch to non-privileged user for security compliance
USER node

# Expose default Azure App Service container port
EXPOSE 8080

# Health check instruction for Azure Container Registry / App Service / Kubernetes
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8080/health || exit 1

# Start production server
CMD ["node", "server.js"]
