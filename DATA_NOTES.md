# Data Notes

## Two kinds of data in this project

1. **NFHS-6 district values (official survey data).** The nutrition figures for
   each city come from the National Family Health Survey NFHS-6 (2023-24),
   published by the International Institute for Population Sciences (IIPS) in the
   State and District Fact Sheets (2026). They cover children under five: stunted,
   wasted and underweight (%). NFHS-5 (2019-21) underweight values are included
   for comparison. Table `district_nutrition` in init_database.sql holds them.

   The unit is the district, not the neighborhood. Each city has one row.
   Mumbai's values are in brackets in the source, which NFHS uses for 25-49 survey
   cases, so they are marked low_sample = 1 and shown with an asterisk.
   Delhi uses the NCT of Delhi total, because the territory has 11 districts.

2. **Sample values (not verified).** Hotspot names, coordinates, beneficiary
   counts, households, livelihoods, incomes and the demographic counts are
   illustrative values entered for demonstration. They are not official data. The
   hotspots are sample neighborhoods within each city's district.

## Source for NFHS-6 values by city

| City      | NFHS-6 area used                    | Source file                          |
|-----------|-------------------------------------|--------------------------------------|
| Bangalore | Bengaluru Urban, Karnataka          | NFHS-6 Karnataka compendium          |
| Delhi     | NCT of Delhi (total)                | NFHS-6 NCT of Delhi compendium       |
| Mumbai    | Mumbai, Maharashtra                 | NFHS-6 Maharashtra compendium        |
| Pune      | Pune, Maharashtra                   | NFHS-6 Maharashtra compendium        |
| Kolkata   | Kolkata, West Bengal                | NFHS-6 West Bengal compendium        |
| Chennai   | Chennai, Tamil Nadu                 | NFHS-6 Tamil Nadu compendium         |
| Hyderabad | Hyderabad, Telangana                | NFHS-6 Telangana compendium          |

## Replacing sample values
Hotspot and livelihood figures still need official sources, such as the National
Food Security Act records and the Periodic Labour Force Survey. Add each figure
with its source and year before using it in a submission.
