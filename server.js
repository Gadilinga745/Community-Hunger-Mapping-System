// Community Hunger Mapping System - Backend (Express + SQLite in memory)
const express = require('express');
const sqlite3 = require('sqlite3').verbose();
const cors = require('cors');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

const db = new sqlite3.Database(':memory:');

const all = (sql, params = []) => new Promise((resolve, reject) =>
  db.all(sql, params, (err, rows) => (err ? reject(err) : resolve(rows))));
const get = (sql, params = []) => new Promise((resolve, reject) =>
  db.get(sql, params, (err, row) => (err ? reject(err) : resolve(row))));

// Wrap async handlers so errors become HTTP 500 responses
const route = (fn) => (req, res) =>
  fn(req, res).catch((err) => res.status(500).json({ error: err.message }));

// ---------- Basic data ----------
app.get('/api/cities', route(async (req, res) => {
  res.json(await all('SELECT * FROM cities ORDER BY name'));
}));

app.get('/api/cities/:id', route(async (req, res) => {
  const city = await get('SELECT * FROM cities WHERE id = ?', [req.params.id]);
  if (!city) return res.status(404).json({ error: 'City not found' });
  const hotspots = await all('SELECT * FROM hunger_hotspots WHERE city_id = ?', [req.params.id]);
  res.json({ city, hotspots });
}));

app.get('/api/hotspots', route(async (req, res) => {
  res.json(await all(`
    SELECT h.*, c.name AS city_name
    FROM hunger_hotspots h JOIN cities c ON h.city_id = c.id
    ORDER BY h.id`));
}));

app.get('/api/hotspots/:id', route(async (req, res) => {
  const hotspot = await get('SELECT * FROM hunger_hotspots WHERE id = ?', [req.params.id]);
  if (!hotspot) return res.status(404).json({ error: 'Hotspot not found' });
  const activities = await all('SELECT * FROM economic_activities WHERE hotspot_id = ?', [req.params.id]);
  const beneficiaries = await get('SELECT * FROM beneficiary_details WHERE hotspot_id = ?', [req.params.id]);
  res.json({ hotspot, activities, beneficiaries });
}));

// ---------- Reports ----------
app.get('/api/reports/city-wise', route(async (req, res) => {
  res.json(await all(`
    SELECT c.name AS city,
           COUNT(h.id) AS num_hotspots,
           COALESCE(SUM(h.num_beneficiaries), 0) AS total_beneficiaries,
           COALESCE(SUM(h.households_affected), 0) AS total_households,
           ROUND(AVG(CASE h.severity_level
                       WHEN 'Critical' THEN 4 WHEN 'High' THEN 3
                       WHEN 'Medium' THEN 2 ELSE 1 END), 2) AS avg_severity
    FROM cities c LEFT JOIN hunger_hotspots h ON c.id = h.city_id
    GROUP BY c.id, c.name
    ORDER BY total_beneficiaries DESC`));
}));

app.get('/api/reports/activity-wise', route(async (req, res) => {
  res.json(await all(`
    SELECT activity_type,
           COUNT(*) AS num_locations,
           SUM(num_involved) AS total_involved,
           ROUND(AVG(monthly_income_per_person), 0) AS avg_monthly_income,
           ROUND(AVG(potential_growth_rate), 1) AS avg_growth_rate,
           SUM(CASE WHEN status = 'Active' THEN 1 ELSE 0 END) AS active_count
    FROM economic_activities
    GROUP BY activity_type
    ORDER BY total_involved DESC`));
}));

app.get('/api/reports/severity-distribution', route(async (req, res) => {
  res.json(await all(`
    SELECT severity_level, COUNT(*) AS count,
           SUM(num_beneficiaries) AS beneficiaries,
           SUM(households_affected) AS households
    FROM hunger_hotspots
    GROUP BY severity_level
    ORDER BY CASE severity_level WHEN 'Critical' THEN 1 WHEN 'High' THEN 2
                                 WHEN 'Medium' THEN 3 ELSE 4 END`));
}));

app.get('/api/reports/beneficiary-demographics', route(async (req, res) => {
  res.json(await get(`
    SELECT SUM(total_individuals) AS total_individuals,
           SUM(children_under_5) AS children_under_5,
           SUM(pregnant_women) AS pregnant_women,
           SUM(elderly_persons) AS elderly_persons,
           SUM(persons_with_disability) AS persons_with_disability
    FROM beneficiary_details`));
}));

// NFHS-6 district values for children under five, one row per city
app.get('/api/reports/health-by-city', route(async (req, res) => {
  res.json(await all(`
    SELECT c.name AS city,
           d.nfhs_area,
           d.underweight_pct,
           d.stunted_pct,
           d.wasted_pct,
           d.nfhs5_underweight_pct,
           d.low_sample
    FROM district_nutrition d
    JOIN cities c ON c.id = d.city_id
    ORDER BY d.underweight_pct DESC`));
}));

app.get('/api/dashboard/summary', route(async (req, res) => {
  const s = await get(`
    SELECT COALESCE(SUM(num_beneficiaries), 0) AS total_beneficiaries,
           COUNT(*) AS total_hotspots,
           SUM(CASE WHEN severity_level = 'Critical' THEN 1 ELSE 0 END) AS critical_hotspots
    FROM hunger_hotspots`);
  const a = await get('SELECT COUNT(*) AS total_activities FROM economic_activities');
  res.json({ ...s, ...a });
}));

// ---------- Start: load data first, then accept requests ----------
db.exec(fs.readFileSync(path.join(__dirname, 'init_database.sql'), 'utf8'), (err) => {
  if (err) {
    console.error('Database initialization failed:', err.message);
    process.exit(1);
  }
  console.log('Sample data and NFHS-6 district values loaded');
  app.listen(PORT, () => console.log(`Server running at http://localhost:${PORT}`));
});
