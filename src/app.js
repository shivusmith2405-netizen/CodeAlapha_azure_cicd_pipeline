/**
 * Express Application Configuration
 * Provides REST endpoints, security headers, static assets, and health checks.
 */

const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const path = require('path');
const os = require('os');

const app = express();

// Security and Logging Middlewares
app.use(
  helmet({
    contentSecurityPolicy: {
      directives: {
        defaultSrc: ["'self'"],
        scriptSrc: ["'self'", "'unsafe-inline'", "https://cdnjs.cloudflare.com", "https://cdn.jsdelivr.net"],
        styleSrc: ["'self'", "'unsafe-inline'", "https://fonts.googleapis.com", "https://cdnjs.cloudflare.com"],
        fontSrc: ["'self'", "https://fonts.gstatic.com", "https://cdnjs.cloudflare.com"],
        imgSrc: ["'self'", "data:", "https:"],
        connectSrc: ["'self'"]
      }
    }
  })
);
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

if (process.env.NODE_ENV !== 'test') {
  app.use(morgan('combined'));
}

// Serve static frontend dashboard
app.use(express.static(path.join(__dirname, 'public')));

// Application Metadata
const APP_METADATA = {
  name: 'CodeAlpha_Azure_CICD_Pipeline',
  version: process.env.APP_VERSION || '1.0.0',
  environment: process.env.NODE_ENV || 'production',
  buildId: process.env.BUILD_ID || 'local-build-001',
  commitSha: process.env.COMMIT_SHA || 'dev-local-head',
  deployedAt: process.env.DEPLOY_TIMESTAMP || new Date().toISOString(),
  azureRegion: process.env.REGION_NAME || 'Azure Cloud (Auto-detected)',
  appServiceInstance: process.env.WEBSITE_INSTANCE_ID || 'standalone-docker-container'
};

const startTime = Date.now();

/**
 * @route GET /health
 * @desc Liveness and Readiness Probe for Docker / Azure App Service
 */
app.get('/health', (req, res) => {
  const memoryUsage = process.memoryUsage();
  const uptimeSeconds = Math.floor((Date.now() - startTime) / 1000);

  const healthData = {
    status: 'UP',
    healthy: true,
    timestamp: new Date().toISOString(),
    uptimeSeconds,
    service: APP_METADATA.name,
    version: APP_METADATA.version,
    memory: {
      rssMb: (memoryUsage.rss / 1024 / 1024).toFixed(2),
      heapUsedMb: (memoryUsage.heapUsed / 1024 / 1024).toFixed(2),
      heapTotalMb: (memoryUsage.heapTotal / 1024 / 1024).toFixed(2)
    }
  };

  return res.status(200).json(healthData);
});

/**
 * @route GET /api/info
 * @desc Application Telemetry & Environment Info for DevOps Dashboard
 */
app.get('/api/info', (req, res) => {
  const uptimeSeconds = Math.floor((Date.now() - startTime) / 1000);
  
  return res.status(200).json({
    app: APP_METADATA,
    system: {
      nodeVersion: process.version,
      platform: os.platform(),
      arch: os.arch(),
      hostname: os.hostname(),
      cpus: os.cpus().length,
      freeMemoryMb: (os.freemem() / 1024 / 1024).toFixed(2),
      totalMemoryMb: (os.totalmem() / 1024 / 1024).toFixed(2),
      uptimeSeconds
    },
    pipelineStages: [
      { name: '1. Source Control', status: 'Passed', tool: 'GitHub / Azure Repos' },
      { name: '2. Continuous Integration', status: 'Passed', tool: 'Azure Pipelines (Lint & Test)' },
      { name: '3. Containerization', status: 'Passed', tool: 'Docker & Azure Container Registry' },
      { name: '4. Continuous Deployment', status: 'Passed', tool: 'Azure App Service (Linux Container)' }
    ]
  });
});

/**
 * @route GET /api/metrics
 * @desc Real-time performance metrics
 */
app.get('/api/metrics', (req, res) => {
  const memory = process.memoryUsage();
  return res.status(200).json({
    timestamp: Date.now(),
    cpuCount: os.cpus().length,
    loadAverage: os.loadavg ? os.loadavg() : [0, 0, 0],
    heapUsedBytes: memory.heapUsed,
    heapTotalBytes: memory.heapTotal,
    residentSetSizeBytes: memory.rss,
    uptimeSeconds: (Date.now() - startTime) / 1000
  });
});

/**
 * Fallback Route
 */
app.get('*', (req, res, next) => {
  if (req.accepts('html')) {
    return res.sendFile(path.join(__dirname, 'public', 'index.html'));
  }
  return res.status(404).json({ error: 'Endpoint Not Found', path: req.originalUrl });
});

// Centralized Error Handler
app.use((err, req, res, next) => {
  console.error('Unhandled Application Error:', err);
  res.status(500).json({
    error: 'Internal Server Error',
    message: process.env.NODE_ENV === 'production' ? 'An unexpected error occurred' : err.message
  });
});

module.exports = app;
