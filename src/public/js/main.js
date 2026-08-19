/**
 * Frontend Interactive Dashboard Logic
 */

let appUptime = 0;

document.addEventListener('DOMContentLoaded', () => {
  fetchAppInfo();
  fetchHealth();
  refreshMetrics();
  
  // Update uptime counter every second
  setInterval(() => {
    appUptime++;
    const hours = Math.floor(appUptime / 3600);
    const minutes = Math.floor((appUptime % 3600) / 60);
    const seconds = appUptime % 60;
    
    let timeStr = '';
    if (hours > 0) timeStr += `${hours}h `;
    if (minutes > 0 || hours > 0) timeStr += `${minutes}m `;
    timeStr += `${seconds}s`;
    
    const uptimeElem = document.getElementById('meta-uptime');
    if (uptimeElem) uptimeElem.textContent = timeStr;
  }, 1000);

  // Poll metrics every 10 seconds
  setInterval(refreshMetrics, 10000);
});

async function fetchAppInfo() {
  try {
    const res = await fetch('/api/info');
    if (!res.ok) throw new Error(`HTTP error! status: ${res.status}`);
    const data = await res.json();
    
    if (data.app) {
      document.getElementById('meta-build-id').textContent = data.app.buildId || 'v1.0.0-prod';
      document.getElementById('env-badge').textContent = (data.app.environment || 'PRODUCTION').toUpperCase();
    }
    
    if (data.system) {
      document.getElementById('val-host').textContent = data.system.hostname || 'container-host';
      document.getElementById('val-cpus').textContent = `${data.system.cpus} Cores`;
      document.getElementById('val-platform').textContent = `${data.system.platform} (${data.system.arch})`;
      appUptime = data.system.uptimeSeconds || 0;
    }
  } catch (err) {
    console.error('Failed to load application info:', err);
  }
}

async function fetchHealth() {
  const startTime = performance.now();
  try {
    const res = await fetch('/health');
    const latency = Math.round(performance.now() - startTime);
    const data = await res.json();
    
    document.getElementById('val-latency').textContent = `${latency} ms`;
    
    if (data.status === 'UP') {
      document.getElementById('app-status-text').textContent = 'SYSTEM ONLINE';
    }
    
    if (data.memory) {
      document.getElementById('val-heap').textContent = `${data.memory.heapUsedMb} MB`;
      document.getElementById('val-heap-pct').textContent = `of ${data.memory.heapTotalMb} MB heap`;
    }
    
    // Display in code viewer by default
    updateCodeViewer('GET /health', res.status, data);
  } catch (err) {
    document.getElementById('app-status-text').textContent = 'CONNECTION ERROR';
    console.error('Health check failed:', err);
  }
}

async function refreshMetrics() {
  try {
    const res = await fetch('/api/metrics');
    if (!res.ok) return;
    const data = await res.json();
    
    if (data.heapUsedBytes && data.heapTotalBytes) {
      const usedMb = (data.heapUsedBytes / 1024 / 1024).toFixed(2);
      const totalMb = (data.heapTotalBytes / 1024 / 1024).toFixed(2);
      document.getElementById('val-heap').textContent = `${usedMb} MB`;
      document.getElementById('val-heap-pct').textContent = `of ${totalMb} MB heap`;
    }
  } catch (err) {
    console.warn('Metrics polling error:', err);
  }
}

async function callApi(endpoint, tabElement) {
  // Update active tab style
  document.querySelectorAll('.api-tab').forEach(tab => tab.classList.remove('active'));
  if (tabElement) {
    tabElement.classList.add('active');
  }

  const startTime = performance.now();
  try {
    const res = await fetch(endpoint);
    const latency = Math.round(performance.now() - startTime);
    const data = await res.json();
    
    document.getElementById('val-latency').textContent = `${latency} ms`;
    updateCodeViewer(`GET ${endpoint}`, res.status, data);
  } catch (err) {
    updateCodeViewer(`GET ${endpoint}`, 500, { error: err.message });
  }
}

function updateCodeViewer(path, status, jsonData) {
  document.getElementById('api-current-path').textContent = path;
  const statusElem = document.getElementById('api-response-status');
  statusElem.textContent = `Status: ${status} ${status === 200 ? 'OK' : 'ERR'}`;
  statusElem.style.color = status === 200 ? 'var(--success)' : '#ef4444';
  
  document.getElementById('api-json-response').textContent = JSON.stringify(jsonData, null, 2);
}
