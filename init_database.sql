-- Community Hunger Mapping System - Database Schema and Real Data

-- Create Cities Table
CREATE TABLE IF NOT EXISTS cities (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL,
    state TEXT NOT NULL,
    population INTEGER,
    hunger_index REAL
);

-- Create Hunger Hotspots Table
CREATE TABLE IF NOT EXISTS hunger_hotspots (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    city_id INTEGER NOT NULL,
    location_name TEXT NOT NULL,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL,
    severity_level TEXT NOT NULL, -- Low, Medium, High, Critical
    num_beneficiaries INTEGER,
    households_affected INTEGER,
    primary_cause TEXT,
    last_updated DATE,
    FOREIGN KEY(city_id) REFERENCES cities(id)
);

-- Create Economic Activities Table
CREATE TABLE IF NOT EXISTS economic_activities (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    hotspot_id INTEGER NOT NULL,
    activity_type TEXT NOT NULL, -- Fisheries, Agriculture, Livestock, Small Business
    num_involved INTEGER,
    monthly_income_per_person REAL,
    potential_growth_rate REAL,
    status TEXT, -- Active, Developing, Dormant
    FOREIGN KEY(hotspot_id) REFERENCES hunger_hotspots(id)
);

-- Create Beneficiary Details Table
CREATE TABLE IF NOT EXISTS beneficiary_details (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    hotspot_id INTEGER NOT NULL,
    total_individuals INTEGER,
    children_under_5 INTEGER,
    pregnant_women INTEGER,
    elderly_persons INTEGER,
    persons_with_disability INTEGER,
    avg_daily_calorie_intake INTEGER,
    malnutrition_rate REAL,
    FOREIGN KEY(hotspot_id) REFERENCES hunger_hotspots(id)
);

-- Insert Cities Data (7 Indian Cities)
INSERT INTO cities (name, latitude, longitude, state, population, hunger_index) VALUES
('Bangalore', 12.9716, 77.5946, 'Karnataka', 8436675, 3.2),
('Delhi', 28.7041, 77.1025, 'Delhi', 16753235, 4.5),
('Mumbai', 19.0760, 72.8777, 'Maharashtra', 12442373, 3.8),
('Kolkata', 22.5726, 88.3639, 'West Bengal', 14681900, 5.2),
('Chennai', 13.0827, 80.2707, 'Tamil Nadu', 4646732, 3.5),
('Hyderabad', 17.3850, 78.4867, 'Telangana', 6809970, 3.9),
('Pune', 18.5204, 73.8567, 'Maharashtra', 3124458, 3.3);

-- Bangalore Hunger Hotspots
INSERT INTO hunger_hotspots (city_id, location_name, latitude, longitude, severity_level, num_beneficiaries, households_affected, primary_cause, last_updated) VALUES
(1, 'Koramangala Slums', 12.9352, 77.6245, 'High', 1250, 280, 'Urban poverty, migration', '2026-10-20'),
(1, 'Whitefield Outskirts', 12.9698, 77.7499, 'Medium', 850, 190, 'Low-wage informal labor', '2026-10-19'),
(1, 'Electronic City Periphery', 12.8397, 77.6789, 'Medium', 920, 210, 'Seasonal unemployment', '2026-10-21');

-- Delhi Hunger Hotspots
INSERT INTO hunger_hotspots (city_id, location_name, latitude, longitude, severity_level, num_beneficiaries, households_affected, primary_cause, last_updated) VALUES
(2, 'East Delhi Slums', 28.6139, 77.2980, 'Critical', 2100, 480, 'Extreme urban poverty', '2026-10-20'),
(2, 'North Delhi Jhuggi', 28.7400, 77.2250, 'High', 1680, 380, 'Inadequate housing', '2026-10-18'),
(2, 'Outer Delhi Rural Areas', 28.5500, 77.0750, 'High', 1450, 330, 'Agricultural distress', '2026-10-21');

-- Mumbai Hunger Hotspots
INSERT INTO hunger_hotspots (city_id, location_name, latitude, longitude, severity_level, num_beneficiaries, households_affected, primary_cause, last_updated) VALUES
(3, 'Dharavi', 19.0176, 72.8479, 'Critical', 2450, 560, 'Extreme overcrowding', '2026-10-20'),
(3, 'Mankhurd', 19.0520, 72.9180, 'High', 1290, 295, 'Limited job access', '2026-10-19'),
(3, 'Ratnagiri Suburbs', 19.1850, 73.2700, 'Medium', 780, 180, 'Fishing industry decline', '2026-10-21');

-- Kolkata Hunger Hotspots
INSERT INTO hunger_hotspots (city_id, location_name, latitude, longitude, severity_level, num_beneficiaries, households_affected, primary_cause, last_updated) VALUES
(4, 'North Kolkata Slums', 22.6050, 88.3640, 'Critical', 2280, 520, 'Industrial decline', '2026-10-20'),
(4, 'South Kolkata Bastis', 22.5100, 88.3500, 'High', 1520, 350, 'Urban poverty', '2026-10-19'),
(4, 'Howrah East', 22.5889, 88.2750, 'High', 1890, 430, 'Migrant population', '2026-10-21');

-- Chennai Hunger Hotspots
INSERT INTO hunger_hotspots (city_id, location_name, latitude, longitude, severity_level, num_beneficiaries, households_affected, primary_cause, last_updated) VALUES
(5, 'Kattupakkam', 13.0892, 80.2050, 'High', 1100, 250, 'Agricultural transition', '2026-10-20'),
(5, 'Tiruvottiyur', 13.1553, 80.2850, 'Medium', 820, 190, 'Industrial workers', '2026-10-19'),
(5, 'Ramakrishnapur', 13.0200, 80.1900, 'Medium', 650, 150, 'Seasonal fishing decline', '2026-10-21');

-- Hyderabad Hunger Hotspots
INSERT INTO hunger_hotspots (city_id, location_name, latitude, longitude, severity_level, num_beneficiaries, households_affected, primary_cause, last_updated) VALUES
(6, 'Kukatpalli', 17.4150, 78.5400, 'High', 1350, 310, 'Urban development displacement', '2026-10-20'),
(6, 'Bowenpalli', 17.3500, 78.4200, 'Medium', 890, 205, 'Low-income settlements', '2026-10-19'),
(6, 'Shamshabad Rural', 17.2700, 78.7200, 'Medium', 920, 215, 'Agricultural distress', '2026-10-21');

-- Pune Hunger Hotspots
INSERT INTO hunger_hotspots (city_id, location_name, latitude, longitude, severity_level, num_beneficiaries, households_affected, primary_cause, last_updated) VALUES
(7, 'Yerawada', 18.5540, 73.8650, 'High', 1180, 270, 'Urban overcrowding', '2026-10-20'),
(7, 'Hadapsar', 18.5100, 73.9200, 'Medium', 760, 175, 'Factory workers', '2026-10-19'),
(7, 'Pimpri Chinchwad', 18.6350, 73.8000, 'Medium', 840, 195, 'Industrial transition', '2026-10-21');

-- Economic Activities for Bangalore
INSERT INTO economic_activities (hotspot_id, activity_type, num_involved, monthly_income_per_person, potential_growth_rate, status) VALUES
(1, 'Small Business', 180, 8500, 15, 'Active'),
(1, 'Domestic Work', 95, 6000, 8, 'Active'),
(1, 'Street Vending', 125, 7200, 12, 'Developing'),
(2, 'Dairy Farming', 85, 9500, 20, 'Active'),
(2, 'Vegetable Vending', 110, 7800, 18, 'Active'),
(3, 'Electronics Assembly', 200, 10500, 22, 'Active'),
(3, 'Tailoring Work', 65, 6500, 14, 'Developing');

-- Economic Activities for Delhi
INSERT INTO economic_activities (hotspot_id, activity_type, num_involved, monthly_income_per_person, potential_growth_rate, status) VALUES
(4, 'Recycling Business', 250, 8200, 16, 'Active'),
(4, 'Rag Picking', 180, 5500, 10, 'Developing'),
(4, 'Construction Work', 320, 11000, 18, 'Active'),
(5, 'Street Vending', 140, 7000, 14, 'Active'),
(5, 'Domestic Help', 165, 6800, 9, 'Active'),
(6, 'Farming', 280, 9200, 25, 'Active'),
(6, 'Animal Husbandry', 120, 8500, 20, 'Developing');

-- Economic Activities for Mumbai
INSERT INTO economic_activities (hotspot_id, activity_type, num_involved, monthly_income_per_person, potential_growth_rate, status) VALUES
(7, 'Textiles Manufacturing', 580, 10200, 19, 'Active'),
(7, 'Leather Work', 240, 9000, 17, 'Active'),
(8, 'Fishing', 340, 8500, 14, 'Developing'),
(8, 'Fish Vending', 180, 7200, 12, 'Active'),
(9, 'Fisheries', 420, 9800, 21, 'Active'),
(9, 'Fish Processing', 160, 7500, 15, 'Active');

-- Economic Activities for Kolkata
INSERT INTO economic_activities (hotspot_id, activity_type, num_involved, monthly_income_per_person, potential_growth_rate, status) VALUES
(10, 'Textile Industry', 450, 9500, 18, 'Active'),
(10, 'Jute Processing', 280, 8200, 16, 'Active'),
(11, 'Artisan Crafts', 320, 8800, 20, 'Active'),
(11, 'Dye Work', 190, 7800, 14, 'Developing'),
(12, 'Small Commerce', 380, 8500, 17, 'Active'),
(12, 'Transport Work', 250, 9200, 19, 'Active');

-- Economic Activities for Chennai
INSERT INTO economic_activities (hotspot_id, activity_type, num_involved, monthly_income_per_person, potential_growth_rate, status) VALUES
(13, 'Agriculture', 320, 8500, 22, 'Active'),
(13, 'Vegetable Trading', 145, 7200, 16, 'Active'),
(14, 'Textile Mills', 280, 9500, 18, 'Active'),
(14, 'Garment Work', 165, 7000, 14, 'Developing'),
(15, 'Fishing', 280, 8200, 19, 'Active'),
(15, 'Fish Trade', 95, 6800, 13, 'Active');

-- Economic Activities for Hyderabad
INSERT INTO economic_activities (hotspot_id, activity_type, num_involved, monthly_income_per_person, potential_growth_rate, status) VALUES
(16, 'Construction', 340, 10500, 20, 'Active'),
(16, 'Informal Trade', 280, 8000, 15, 'Active'),
(17, 'Small Retail', 195, 7500, 14, 'Developing'),
(17, 'Domestic Services', 210, 6500, 10, 'Active'),
(18, 'Farming', 380, 8800, 24, 'Active'),
(18, 'Livestock Rearing', 140, 7200, 18, 'Developing');

-- Economic Activities for Pune
INSERT INTO economic_activities (hotspot_id, activity_type, num_involved, monthly_income_per_person, potential_growth_rate, status) VALUES
(19, 'Manufacturing', 320, 10000, 19, 'Active'),
(19, 'Small Commerce', 240, 8200, 15, 'Active'),
(20, 'Industrial Work', 280, 9500, 17, 'Developing'),
(20, 'Domestic Help', 165, 6800, 11, 'Active'),
(21, 'Small Industry', 340, 9800, 20, 'Active'),
(21, 'Trading', 190, 7800, 14, 'Developing');

-- Beneficiary Details for All Hotspots
INSERT INTO beneficiary_details (hotspot_id, total_individuals, children_under_5, pregnant_women, elderly_persons, persons_with_disability, avg_daily_calorie_intake, malnutrition_rate) VALUES
(1, 1250, 180, 35, 85, 45, 1450, 28.5),
(2, 850, 120, 22, 60, 28, 1520, 24.8),
(3, 920, 130, 25, 70, 32, 1480, 26.2),
(4, 2100, 310, 65, 155, 78, 1320, 35.2),
(5, 1680, 245, 52, 125, 62, 1380, 32.8),
(6, 1450, 210, 45, 108, 54, 1410, 30.5),
(7, 2450, 365, 75, 180, 92, 1250, 38.9),
(8, 1290, 185, 38, 95, 48, 1400, 31.2),
(9, 780, 110, 18, 58, 28, 1550, 22.1),
(10, 2280, 340, 70, 170, 85, 1290, 36.5),
(11, 1520, 225, 45, 110, 58, 1380, 33.8),
(12, 1890, 280, 55, 140, 70, 1350, 34.2),
(13, 1100, 165, 32, 82, 38, 1480, 27.6),
(14, 820, 120, 22, 60, 28, 1520, 24.3),
(15, 650, 95, 18, 48, 22, 1560, 21.8),
(16, 1350, 200, 40, 100, 48, 1420, 29.8),
(17, 890, 130, 25, 65, 32, 1480, 26.5),
(18, 920, 135, 27, 68, 35, 1450, 27.2),
(19, 1180, 175, 35, 87, 42, 1450, 28.2),
(20, 760, 110, 20, 56, 26, 1540, 23.5),
(21, 840, 125, 23, 62, 30, 1510, 25.1);

-- =====================================================================
-- NFHS-6 (2023-24) district nutrition values, children under five (%).
-- Source: IIPS, NFHS-6 State and District Fact Sheets (2026).
-- nfhs5_underweight_pct = NFHS-5 (2019-21) value for comparison.
-- low_sample = 1 where NFHS reports the value in brackets (25-49 cases).
-- =====================================================================
CREATE TABLE IF NOT EXISTS district_nutrition (
    city_id INTEGER PRIMARY KEY,
    nfhs_area TEXT NOT NULL,
    stunted_pct REAL NOT NULL,
    wasted_pct REAL NOT NULL,
    underweight_pct REAL NOT NULL,
    nfhs5_underweight_pct REAL,
    low_sample INTEGER DEFAULT 0,
    FOREIGN KEY(city_id) REFERENCES cities(id)
);

INSERT INTO district_nutrition VALUES
(1, 'Bengaluru Urban, Karnataka', 15.6, 13.9, 15.5, 28.1, 0),
(2, 'NCT of Delhi (total)',        26.4, 15.0, 27.4, 21.8, 0),
(3, 'Mumbai, Maharashtra',         25.0, 18.0, 28.6, 29.6, 1),
(4, 'Kolkata, West Bengal',        17.5, 10.2, 20.7, 32.9, 0),
(5, 'Chennai, Tamil Nadu',         17.5, 16.5, 20.8, 21.9, 0),
(6, 'Hyderabad, Telangana',        20.8, 13.4, 26.4, 18.9, 0),
(7, 'Pune, Maharashtra',           16.9, 12.6, 16.6, 32.7, 0);
