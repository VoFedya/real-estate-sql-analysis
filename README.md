# Real Estate Market Analysis in SQL (Saint Petersburg and Leningrad Oblast)

SQL project (Yandex Practicum data analyst track). A real estate agency from Petrozavodsk plans to enter the Saint Petersburg and Leningrad Oblast market and move its main office there. The goal is to find the most promising property segments and the best timing, using archived Yandex Real Estate listings for several years.

## Tasks

1. **Listing activity time:** which market segments of Saint Petersburg and the Leningrad Oblast have the shortest or longest listing periods, and how area, price per m², rooms, balconies and floor relate to them.
2. **Seasonality:** in which months listings are published and removed most, whether the two match, and how price per m² and apartment area change by month.
3. **Leningrad Oblast settlements:** where listings are most active, where the share of removed listings (a proxy for sales) is highest, price and area by settlement, and where property sells faster or slower.

## Approach

- **Outlier filtering:** extreme values are cut using percentiles (99th percentile for area, rooms, balconies and ceiling height; 1st percentile for ceiling height), keeping rows with missing values where they are legitimate.
- **Segmentation by listing period:** active (not yet removed), up to a month, up to a quarter, up to half a year, over half a year.
- **Region split:** Saint Petersburg vs. the Leningrad Oblast.
- **Techniques:** CTEs, `PERCENTILE_DISC` / `PERCENTILE_CONT`, `CASE`, `FILTER`, window functions (`RANK`), joins, date extraction.

## Data

The `real_estate` schema (not included in this repository) contains:

- `flats`: property characteristics (`id`, `city_id`, `type_id`, `total_area`, `rooms`, `balcony`, `ceiling_height`, `floor`)
- `advertisement`: listing data (`id`, `first_day_exposition`, `days_exposition`, `last_price`)
- `city`: settlement names (`city_id`, `city`)

Tasks 1 and 2 are restricted to cities (`type_id = 'F8EM'`). Task 3 covers settlements of the Leningrad Oblast (Saint Petersburg, `city_id = '6X8I'`, is excluded) with more than 50 listings.

## Repository contents

```
real-estate-sql-analysis/
├── real_estate_analysis.sql   # queries for Tasks 1–3
└── README.md
```

## Findings

_Add a short summary here for each task: which segments sell fastest and slowest, which months are most active, which settlements stand out, and your recommendation for the agency._

## Dashboard

_Add the link to your DataLens dashboard here once it is ready._
