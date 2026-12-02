// Community Hunger Mapping System - Frontend (Leaflet map + Chart.js reports)
const API = '/api';
const SEVERITY_COLORS = { Critical: '#b71c1c', High: '#f57c00', Medium: '#fbc02d', Low: '#388e3c' };
const charts = {};
let map, markerLayer, hotspots = [];

const fmt = (n) => Number(n || 0).toLocaleString('en-IN');
const getJSON = (url) => fetch(API + url).then((r) => {
  if (!r.ok) throw new Error(`${url} failed with ${r.status}`);
  return r.json();
});

document.addEventListener('DOMContentLoaded', init);

async function init() {
  map = L.map('map').setView([20.5937, 78.9629], 5);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '&copy; OpenStreetMap contributors', maxZoom: 19
  }).addTo(map);
  markerLayer = L.layerGroup().addTo(map);
  try {
    await Promise.all([loadSummary(), loadCities(), loadHotspots(), loadReports()]);
  } catch (err) {
    console.error(err);
    document.getElementById('hotspotsLoading').textContent =
      'Could not load data. Make sure the server is running (npm start).';
  }
}

async function loadSummary() {
  const d = await getJSON('/dashboard/summary');
  document.getElementById('totalBeneficiaries').textContent = fmt(d.total_beneficiaries);
  document.getElementById('totalHotspots').textContent = d.total_hotspots;
  document.getElementById('criticalHotspots').textContent = d.critical_hotspots;
  document.getElementById('totalActivities').textContent = d.total_activities;
}

async function loadCities() {
  const cities = await getJSON('/cities');
  const select = document.getElementById('cityFilter');
  cities.forEach((c) => {
    const opt = document.createElement('option');
    opt.value = c.id;
    opt.textContent = c.name;
    select.appendChild(opt);
  });
}

async function loadHotspots() {
  hotspots = await getJSON('/hotspots');
  renderAll();
}

// ---------- Filters (run in the browser on the data from the API) ----------
function getFiltered() {
  const city = document.getElementById('cityFilter').value;
  const sev = document.getElementById('severityFilter').value;
  const q = document.getElementById('searchInput').value.trim().toLowerCase();
  return hotspots.filter((h) =>
    (!city || String(h.city_id) === city) &&
    (!sev || h.severity_level === sev) &&
    (!q || h.location_name.toLowerCase().includes(q)));
}

function renderAll() {
  const list = getFiltered();
  renderMap(list);
  renderTable(list);
}

function filterByCity() { renderAll(); }
function filterBySeverity() { renderAll(); }
function searchLocations() { renderAll(); }

function resetFilters() {
  document.getElementById('cityFilter').value = '';
  document.getElementById('severityFilter').value = '';
  document.getElementById('searchInput').value = '';
  renderAll();
}

// ---------- Map ----------
function renderMap(list) {
  markerLayer.clearLayers();
  list.forEach((h) => {
    L.circleMarker([h.latitude, h.longitude], {
      radius: 9, color: '#333', weight: 1,
      fillColor: SEVERITY_COLORS[h.severity_level] || '#2196f3', fillOpacity: 0.9
    }).bindPopup(`
      <strong>${h.location_name}</strong><br>
      City: ${h.city_name}<br>
      Severity: ${h.severity_level}<br>
      Beneficiaries: ${fmt(h.num_beneficiaries)}<br>
      Households: ${fmt(h.households_affected)}<br>
      Cause: ${h.primary_cause}<br>
      Last updated: ${h.last_updated}`).addTo(markerLayer);
  });
  if (list.length) {
    map.fitBounds(L.latLngBounds(list.map((h) => [h.latitude, h.longitude])), { padding: [30, 30] });
  }
}

// ---------- Hotspot table ----------
function renderTable(list) {
  document.getElementById('hotspotsLoading').style.display = 'none';
  document.getElementById('hotspotsTable').style.display = 'table';
  const body = document.getElementById('hotspotsBody');
  if (!list.length) {
    body.innerHTML = '<tr><td colspan="6">No hotspots match the current filters.</td></tr>';
    return;
  }
  body.innerHTML = list.map((h) => `
    <tr>
      <td>${h.location_name}</td>
      <td>${h.city_name}</td>
      <td class="severity-${h.severity_level.toLowerCase()}">${h.severity_level}</td>
      <td>${fmt(h.num_beneficiaries)}</td>
      <td>${fmt(h.households_affected)}</td>
      <td>${h.primary_cause}</td>
    </tr>`).join('');
}

// ---------- Reports ----------
function makeChart(key, canvasId, config) {
  if (charts[key]) charts[key].destroy();
  charts[key] = new Chart(document.getElementById(canvasId), config);
}

async function loadReports() {
  await Promise.all([cityReport(), activityReport(), severityReport(), demographicsReport()]);
}

async function cityReport() {
  const data = await getJSON('/reports/city-wise');
  document.getElementById('cityTable').innerHTML =
    '<thead><tr><th>City</th><th>Hotspots</th><th>Beneficiaries</th><th>Households</th><th>Avg Severity (1-4)</th></tr></thead><tbody>' +
    data.map((r) => `<tr><td>${r.city}</td><td>${r.num_hotspots}</td><td>${fmt(r.total_beneficiaries)}</td>
      <td>${fmt(r.total_households)}</td><td>${r.avg_severity ?? '-'}</td></tr>`).join('') + '</tbody>';

  makeChart('cityBen', 'cityBeneficiariesChart', {
    type: 'bar',
    data: { labels: data.map((r) => r.city),
      datasets: [{ label: 'Beneficiaries (sample)', data: data.map((r) => r.total_beneficiaries),
        backgroundColor: 'rgba(102,126,234,0.6)' }] },
    options: { responsive: true, maintainAspectRatio: false, scales: { y: { beginAtZero: true } } }
  });
  makeChart('cityHot', 'cityHotspotsChart', {
    type: 'doughnut',
    data: { labels: data.map((r) => r.city),
      datasets: [{ label: 'Hotspots', data: data.map((r) => r.num_hotspots) }] },
    options: { responsive: true, maintainAspectRatio: false }
  });
}

async function activityReport() {
  const data = await getJSON('/reports/activity-wise');
  document.getElementById('activityTable').innerHTML =
    '<thead><tr><th>Activity</th><th>Locations</th><th>People Involved</th><th>Avg Monthly Income</th><th>Avg Growth %</th><th>Active Units</th></tr></thead><tbody>' +
    data.map((r) => `<tr><td>${r.activity_type}</td><td>${r.num_locations}</td><td>${fmt(r.total_involved)}</td>
      <td>₹${fmt(r.avg_monthly_income)}</td><td>${r.avg_growth_rate}%</td><td>${r.active_count}</td></tr>`).join('') + '</tbody>';

  makeChart('activity', 'activityChart', {
    type: 'bar',
    data: { labels: data.map((r) => r.activity_type),
      datasets: [{ label: 'People Involved (sample)', data: data.map((r) => r.total_involved),
        backgroundColor: 'rgba(118,75,162,0.6)' }] },
    options: { indexAxis: 'y', responsive: true, maintainAspectRatio: false, scales: { x: { beginAtZero: true } } }
  });
}

async function severityReport() {
  const data = await getJSON('/reports/severity-distribution');
  document.getElementById('severityTable').innerHTML =
    '<thead><tr><th>Severity</th><th>Hotspots</th><th>Beneficiaries</th><th>Households</th></tr></thead><tbody>' +
    data.map((r) => `<tr><td class="severity-${r.severity_level.toLowerCase()}">${r.severity_level}</td>
      <td>${r.count}</td><td>${fmt(r.beneficiaries)}</td><td>${fmt(r.households)}</td></tr>`).join('') + '</tbody>';

  makeChart('severity', 'severityChart', {
    type: 'pie',
    data: { labels: data.map((r) => r.severity_level),
      datasets: [{ data: data.map((r) => r.count),
        backgroundColor: data.map((r) => SEVERITY_COLORS[r.severity_level]) }] },
    options: { responsive: true, maintainAspectRatio: false }
  });
}

async function demographicsReport() {
  const d = await getJSON('/reports/beneficiary-demographics');
  makeChart('demo', 'demographicsChart', {
    type: 'bar',
    data: { labels: ['Children under 5', 'Pregnant women', 'Elderly', 'Persons with disability'],
      datasets: [{ label: 'Persons (sample)', backgroundColor: 'rgba(102,126,234,0.6)',
        data: [d.children_under_5, d.pregnant_women, d.elderly_persons, d.persons_with_disability] }] },
    options: { responsive: true, maintainAspectRatio: false, scales: { y: { beginAtZero: true } } }
  });

  // NFHS-6 district values (official survey data), compared with NFHS-5
  const health = await getJSON('/reports/health-by-city');
  makeChart('health', 'healthChart', {
    type: 'bar',
    data: {
      labels: health.map((r) => r.city + (r.low_sample ? ' *' : '')),
      datasets: [
        { label: 'Underweight, NFHS-6 2023-24 (%)', data: health.map((r) => r.underweight_pct),
          backgroundColor: 'rgba(183,28,28,0.7)' },
        { label: 'Underweight, NFHS-5 2019-21 (%)', data: health.map((r) => r.nfhs5_underweight_pct),
          backgroundColor: 'rgba(158,158,158,0.6)' }
      ]
    },
    options: { responsive: true, maintainAspectRatio: false, scales: { y: { beginAtZero: true } } }
  });
}

// ---------- Tabs ----------
function switchTab(tabName) {
  document.querySelectorAll('.tab-content').forEach((t) => t.classList.remove('active'));
  document.querySelectorAll('.tab-button').forEach((b) => b.classList.remove('active'));
  document.getElementById(tabName).classList.add('active');
  event.target.classList.add('active');
  setTimeout(() => Object.values(charts).forEach((c) => c.resize()), 100);
}
