/* Module 1 project: data analysis for a real estate agency
 * Part 2. Solving ad hoc tasks
 *
 * Author: Fedor Vo
 * Date: 6 June
*/

-- Task 1: Listing activity time
-- The query result should answer these questions:
-- 1. Which segments of the real estate market in Saint Petersburg and the towns of the
--    Leningrad Oblast have the shortest or longest listing activity periods?
-- 2. Which property characteristics, including area, average price per square meter,
--    number of rooms and balconies and other parameters, affect listing activity time?
--    How do these dependencies vary between the regions?
-- 3. Are there differences between Saint Petersburg and the Leningrad Oblast in the results?

-- Outliers are defined by percentile values (99th percentile, and the 1st percentile for ceiling height)
WITH limits AS (
    SELECT
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY total_area) AS total_area_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY rooms) AS rooms_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY balcony) AS balcony_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY ceiling_height) AS ceiling_height_limit_h,
        PERCENTILE_DISC(0.01) WITHIN GROUP (ORDER BY ceiling_height) AS ceiling_height_limit_l
    FROM real_estate.flats
),
-- IDs of listings that do not contain outliers
filtered_id AS(
    SELECT id
    FROM real_estate.flats
    WHERE
        total_area < (SELECT total_area_limit FROM limits)
        AND (rooms < (SELECT rooms_limit FROM limits) OR rooms IS NULL)
        AND (balcony < (SELECT balcony_limit FROM limits) OR balcony IS NULL)
        AND ((ceiling_height < (SELECT ceiling_height_limit_h FROM limits)
            AND ceiling_height > (SELECT ceiling_height_limit_l FROM limits)) OR ceiling_height IS NULL)
            AND type_id = 'F8EM' -- type: city
    ),
locations AS(
	SELECT
		CASE
			WHEN city_id = '6X8I' THEN 'Saint Petersburg'
			ELSE 'Leningrad Oblast'
		END AS region,
		*
	FROM real_estate.flats
),
intervals AS (
	SELECT a.id,
		region,
		CASE
			WHEN a.days_exposition IS NULL THEN 1
			WHEN (a.days_exposition > 0) AND (a.days_exposition <31) THEN 2
			WHEN (a.days_exposition > 30) AND (a.days_exposition < 91) THEN 3
			WHEN (a.days_exposition >= 91) AND (a.days_exposition < 181) THEN 4
			ELSE 5
		END AS exposition_range,
		last_price::real / total_area AS price_per_m,
		total_area,
		rooms,
		balcony,
		floor
	FROM locations l
	LEFT JOIN real_estate.advertisement a ON l.id = a.id
	ORDER BY region, exposition_range
)
SELECT region,
	CASE
		WHEN exposition_range = 1 THEN 'active'
		WHEN exposition_range = 2 THEN 'month'
		WHEN exposition_range = 3 THEN 'quarter'
		WHEN exposition_range = 4 THEN 'half a year'
		WHEN exposition_range = 5 THEN 'over half a year'
	END AS exposition_range,
	AVG(price_per_m)::int AS avg_price_per_m,
	AVG(total_area)::int AS avg_total_area,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY rooms) AS median_rooms,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY balcony) AS median_balcony,
	PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY floor) AS median_floor
FROM intervals i
WHERE id IN (SELECT * FROM filtered_id)
GROUP BY region, exposition_range
ORDER BY region DESC;



-- Task 2: Listing seasonality
-- The query result should answer these questions:
-- 1. In which months is the activity of publishing property listings highest?
--    And in which months is the activity of removing them highest? This shows the dynamics of buyer activity.
-- 2. Do the periods of active listing publication match the periods
--    of increased property sales (by the months listings were removed)?
-- 3. How do seasonal fluctuations affect the average price per square meter and the average apartment area?
--    What can be said about how these parameters depend on the month?

WITH limits AS (
    SELECT
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY total_area) AS total_area_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY rooms) AS rooms_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY balcony) AS balcony_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY ceiling_height) AS ceiling_height_limit_h,
        PERCENTILE_DISC(0.01) WITHIN GROUP (ORDER BY ceiling_height) AS ceiling_height_limit_l
    FROM real_estate.flats
),
-- IDs of listings that do not contain outliers
filtered_id AS(
    SELECT id
    FROM real_estate.flats
    WHERE
        total_area < (SELECT total_area_limit FROM limits)
        AND (rooms < (SELECT rooms_limit FROM limits) OR rooms IS NULL)
        AND (balcony < (SELECT balcony_limit FROM limits) OR balcony IS NULL)
        AND ((ceiling_height < (SELECT ceiling_height_limit_h FROM limits)
        AND ceiling_height > (SELECT ceiling_height_limit_l FROM limits)) OR ceiling_height IS NULL)
            AND type_id = 'F8EM' -- type: city
),
date_published AS (
	SELECT
		EXTRACT(MONTH FROM a.first_day_exposition) AS month_published,
		COUNT(EXTRACT(MONTH FROM a.first_day_exposition)) AS total
	FROM real_estate.advertisement a
	WHERE a.id IN (SELECT * FROM filtered_id)
	GROUP BY EXTRACT(MONTH FROM a.first_day_exposition)
),
date_withdrew AS (
	SELECT
		EXTRACT(MONTH FROM a.first_day_exposition + days_exposition::int) AS month_withdrew,
		COUNT(EXTRACT(MONTH FROM a.first_day_exposition + days_exposition::int)) AS total,
		AVG(last_price) AS last_price, -- price is calculated here because we are interested in the price in the month of sale
		AVG(total_area) AS total_area -- same principle
	FROM real_estate.advertisement a
	JOIN real_estate.flats f ON a.id = f.id
	WHERE days_exposition IS NOT NULL AND f.id IN (SELECT * FROM filtered_id)
	GROUP BY EXTRACT(MONTH FROM a.first_day_exposition + days_exposition::int)
),
data_by_month AS (
	SELECT month_published,
		dp.total AS total_published,
		dw.total AS total_withdrew,
		ROUND(dw.total::NUMERIC / dp.total, 2) AS ratio,
		RANK() OVER(ORDER BY dp.total DESC) AS rank_published,
		RANK() OVER(ORDER BY dw.total DESC) AS rank_withdrew,
		(last_price / total_area)::int AS avg_price_per_m,
		total_area::int AS avg_area
	FROM date_published dp
	INNER JOIN date_withdrew dw ON dp.month_published = dw.month_withdrew
	ORDER BY month_published
)
SELECT *
FROM data_by_month;



-- Task 3: Analysis of the Leningrad Oblast real estate market
-- The query result should answer these questions:
-- 1. In which settlements of the Leningrad Oblast are property sale listings published most actively?
-- 2. In which settlements of the Leningrad Oblast is the share of listings removed from publication highest?
--    This may indicate a high share of properties sold.
-- 3. What are the average price per square meter and the average area of apartments sold in different settlements?
--    Do these metrics vary between settlements?
-- 4. Among the selected settlements, which stand out by listing duration?
--    That is, where does property sell faster, and where slower?

WITH limits AS (
    SELECT
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY total_area) AS total_area_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY rooms) AS rooms_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY balcony) AS balcony_limit,
        PERCENTILE_DISC(0.99) WITHIN GROUP (ORDER BY ceiling_height) AS ceiling_height_limit_h,
        PERCENTILE_DISC(0.01) WITHIN GROUP (ORDER BY ceiling_height) AS ceiling_height_limit_l
    FROM real_estate.flats
),
filtered_flats AS(
    SELECT city,
    	f.city_id,
    	total_area,
    	a.days_exposition,
    	a.last_price
    FROM real_estate.flats f
    JOIN real_estate.city c ON f.city_id = c.city_id
    JOIN real_estate.advertisement a ON f.id = a.id
    WHERE
        total_area < (SELECT total_area_limit FROM limits)
        AND (rooms < (SELECT rooms_limit FROM limits) OR rooms IS NULL)
        AND (balcony < (SELECT balcony_limit FROM limits) OR balcony IS NULL)
        AND ((ceiling_height < (SELECT ceiling_height_limit_h FROM limits)
            AND ceiling_height > (SELECT ceiling_height_limit_l FROM limits)) OR ceiling_height IS NULL)
            AND f.city_id != '6X8I' -- exclude Saint Petersburg
),
city_count AS (
	SELECT city,
		COUNT(*) AS num_offers,
		COUNT(days_exposition) FILTER (WHERE ff.days_exposition IS NOT NULL) AS num_withdrew,
		COUNT(days_exposition) FILTER (WHERE ff.days_exposition IS NOT NULL)::float / COUNT(*) AS ratio,
		AVG(days_exposition)::int AS avg_days_on_sales,
		(AVG(last_price) / AVG(total_area))::int AS avg_price_per_m,
		AVG(total_area)::int AS avg_area
	FROM filtered_flats ff
	GROUP BY city
)
SELECT *
FROM city_count
WHERE num_offers > 50
ORDER BY num_offers DESC
LIMIT 15;
