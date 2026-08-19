/**
 * Unit and Integration Test Suite
 * Validates endpoints, health probes, and error handling for Azure CI/CD Pipeline.
 */

const request = require('supertest');
const app = require('../src/app');

describe('CodeAlpha DevOps CI/CD - Application Test Suite', () => {
  describe('GET /health - Liveness/Readiness Probe', () => {
    it('should return 200 OK with UP status and memory telemetry', async () => {
      const res = await request(app).get('/health');
      expect(res.statusCode).toBe(200);
      expect(res.body).toHaveProperty('status', 'UP');
      expect(res.body).toHaveProperty('healthy', true);
      expect(res.body).toHaveProperty('service', 'CodeAlpha_Azure_CICD_Pipeline');
      expect(res.body).toHaveProperty('memory');
      expect(res.body.memory).toHaveProperty('heapUsedMb');
    });
  });

  describe('GET /api/info - Application & Environment Telemetry', () => {
    it('should return 200 OK with runtime metadata and pipeline stages', async () => {
      const res = await request(app).get('/api/info');
      expect(res.statusCode).toBe(200);
      expect(res.body).toHaveProperty('app');
      expect(res.body.app).toHaveProperty('name', 'CodeAlpha_Azure_CICD_Pipeline');
      expect(res.body).toHaveProperty('system');
      expect(res.body.system).toHaveProperty('nodeVersion');
      expect(res.body).toHaveProperty('pipelineStages');
      expect(Array.isArray(res.body.pipelineStages)).toBe(true);
      expect(res.body.pipelineStages.length).toBe(4);
    });
  });

  describe('GET /api/metrics - Real-time Performance Metrics', () => {
    it('should return 200 OK with memory, CPU count, and uptime', async () => {
      const res = await request(app).get('/api/metrics');
      expect(res.statusCode).toBe(200);
      expect(res.body).toHaveProperty('heapUsedBytes');
      expect(res.body).toHaveProperty('cpuCount');
      expect(res.body).toHaveProperty('uptimeSeconds');
      expect(typeof res.body.uptimeSeconds).toBe('number');
    });
  });

  describe('GET / - Web Dashboard Serving', () => {
    it('should serve HTML dashboard', async () => {
      const res = await request(app).get('/');
      expect(res.statusCode).toBe(200);
      expect(res.headers['content-type']).toContain('text/html');
    });
  });

  describe('GET /non-existent-api - 404 JSON Handler', () => {
    it('should return 404 JSON for unknown API endpoints', async () => {
      const res = await request(app)
        .get('/api/does-not-exist')
        .set('Accept', 'application/json');
      expect(res.statusCode).toBe(404);
      expect(res.body).toHaveProperty('error', 'Endpoint Not Found');
    });
  });
});
