-- Day 3: Size bands, agencies table, and JOINs

-- Query 1: Check the size bands
SELECT size_band, COUNT(*) AS num_contracts,
       MIN(award_amount) AS smallest, MAX(award_amount) AS largest
FROM contracts_all
GROUP BY size_band;

-- Query 2: INNER JOIN - contracts with agency abbreviation and budget
SELECT c.award_id, c.recipient_name, c.award_amount,
       a.abbreviation, a.budget_authority_amount
FROM contracts_all c
INNER JOIN agencies a ON c.awarding_agency = a.agency_name
ORDER BY c.award_amount DESC
LIMIT 20;

-- Query 3: LEFT JOIN - contracts whose agency didn't match
SELECT c.awarding_agency, COUNT(*) AS num_contracts
FROM contracts_all c
LEFT JOIN agencies a ON c.awarding_agency = a.agency_name
WHERE a.agency_name IS NULL
GROUP BY c.awarding_agency;

-- Query 4: Contracts per agency and size band
SELECT a.abbreviation, c.size_band, COUNT(*) AS num_contracts
FROM contracts_all c
JOIN agencies a ON c.awarding_agency = a.agency_name
GROUP BY a.abbreviation, c.size_band
ORDER BY a.abbreviation, c.size_band;

-- Query 5: Government-to-government transfers
SELECT recipient_name, awarding_agency, award_amount
FROM contracts_all
WHERE recipient_name ILIKE '%DEPARTMENT OF%'
ORDER BY award_amount DESC;

-- Query 6: Top 3 recipients in each agency (two CTEs + window function + JOIN)
-- Note: can't filter on rn in the same SELECT that creates it
WITH recipient_totals AS (
    SELECT awarding_agency, recipient_name, SUM(award_amount) AS total_value
    FROM contracts_all
    GROUP BY awarding_agency, recipient_name
),
ranked AS (
    SELECT awarding_agency, recipient_name, total_value,
           ROW_NUMBER() OVER (PARTITION BY awarding_agency
                              ORDER BY total_value DESC) AS rn
    FROM recipient_totals
)
SELECT a.abbreviation, r.recipient_name, r.total_value, r.rn
FROM ranked r
JOIN agencies a ON r.awarding_agency = a.agency_name
WHERE r.rn <= 3
ORDER BY a.abbreviation, r.rn;

-- Query 7: Median vs average award by size band
SELECT size_band,
       COUNT(*) AS num_contracts,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY award_amount)::numeric, 0) AS median_award,
       ROUND(AVG(award_amount)::numeric, 0) AS avg_award
FROM contracts_all
GROUP BY size_band
ORDER BY median_award;
