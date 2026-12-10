-- Day 2: SQL analysis on USAspending contracts (top 2,000 by amount, Nov 2026)

-- Query 1: How big is the data?
SELECT COUNT(*) AS total_contracts,
       SUM(award_amount) AS total_value,
       ROUND(AVG(award_amount)) AS avg_value
FROM contracts;

-- Query 2: Top 10 agencies by spending
SELECT awarding_agency,
       COUNT(*) AS num_contracts,
       SUM(award_amount) AS total_value
FROM contracts
GROUP BY awarding_agency
ORDER BY total_value DESC
LIMIT 10;

-- Query 3: Top 10 companies by money received
SELECT recipient_name,
       COUNT(*) AS num_contracts,
       SUM(award_amount) AS total_value
FROM contracts
GROUP BY recipient_name
ORDER BY total_value DESC
LIMIT 10;

-- Query 4: Share of money going to the top 10 recipients (CTE)
-- Note: ROUND(x, 1) needs numeric in Postgres, so cast with ::numeric
WITH recipient_totals AS (
    SELECT recipient_name, SUM(award_amount) AS total_value
    FROM contracts
    GROUP BY recipient_name
),
top10 AS (
    SELECT total_value FROM recipient_totals
    ORDER BY total_value DESC
    LIMIT 10
)
SELECT ROUND(
    (100.0 * (SELECT SUM(total_value) FROM top10)
     / (SELECT SUM(total_value) FROM recipient_totals))::numeric
, 1) AS top10_share_pct;

-- Query 5: Contracts started per year
SELECT EXTRACT(YEAR FROM start_date) AS start_year,
       COUNT(*) AS num_contracts,
       SUM(award_amount) AS total_value
FROM contracts
GROUP BY start_year
ORDER BY start_year;

-- Query 6: Biggest contract in each agency (window function)
SELECT awarding_agency, recipient_name, award_amount
FROM (
    SELECT awarding_agency, recipient_name, award_amount,
           ROW_NUMBER() OVER (PARTITION BY awarding_agency
                              ORDER BY award_amount DESC) AS rn
    FROM contracts
) ranked
WHERE rn = 1
ORDER BY award_amount DESC;

-- Query 7: Contracts that mention software or AI in the description
SELECT awarding_agency, recipient_name, award_amount, description
FROM contracts
WHERE description ILIKE '%software%' 
OR description ILIKE '%AI%';