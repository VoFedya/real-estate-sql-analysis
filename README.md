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

**1. Listing activity time**
- In Saint Petersburg, more expensive apartments stay on the market longer: listings active for 6+ months averaged ~4% more per m² than those removed within a month.
- In the Leningrad Oblast, the opposite holds: apartments removed within a month averaged ~8% more per m² than those listed for 6+ months.
- Rooms, balconies and floor barely differ between segments (typically 2 rooms, 1 balcony), so price and area are the main factors.

**2. Seasonality**
- New listings peak from February to April (~1,650 per month).
- Removals stay steady at ~1,200 per month, except in May and June (~750).
- From February to June, removals were only 65–80% of new listings; in the second half of the year the ratio is close to 1:1.
- Price per m² (~108k ₽) and average area (~60 m²) show no meaningful seasonal change.
- *Note: the analysis combines all years; partial years at the start or end of the data may affect the monthly ratios.*

**3. Leningrad Oblast settlements**
- Most listings: Murino (568), Kudrovo (463), Shushary (404).
- Highest share of removed listings: Murino, Kudrovo and Shushary (~93%), followed by Pargolovo (92.6%).
- Highest price per m²: Pushkin (~105k ₽) and Sestroretsk (~103k ₽), which also have the largest apartments.
- Fastest sales: Kolpino (147 days on average); slowest: Sestroretsk (215 days).

## Recommendation
- Focus on Saint Petersburg: demand is high all year and prices are higher than in the region.
- Plan the main sales push for the second half of the year, and use the first half to build listings and the agency's presence.
- In the region, start with Murino, Kudrovo and Shushary, which have high volume and a high share of closed listings.

## Dashboard
[DataLens dashboard](https://datalens.yandex/tcd7o8705v8yf)
