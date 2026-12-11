# FedSpend AI - Notes

## Setup
- Postgres runs on port 5433 (not 5432)
- Database: fedspend
- Data source: USAspending.gov API (official US federal spending data, updated daily)

## Day 1

### Columns
- internal_id: USAspending's internal number for the award
- Award ID: official contract number
- Recipient Name: company that received the contract
- Award Amount: total lifetime value of the contract, not just November
- Awarding Agency: government department paying for the contract
- Start Date: when the contract began (can be decades ago)
- Description: what the contract is for
- awarding_agency_id: ID number for the agency
- agency_slug: short text name of the agency, used in URLs
- generated_internal_id: unique key combining contract details

### What I found
- Total rows: 2,000
- Agency that spent the most: Department of Energy, about 435.7 billion
- Biggest single award: NATIONAL TECHNOLOGY & ENGINEERING SOLUTIONS OF SANDIA, LLC, about 44.2 billion, Department of Energy (runs Sandia National Labs)
- Most contracts started 2024-2026; oldest still active is from 1978
- Data = top 2,000 contracts by amount with activity in Nov 2026, so small contracts are missing

### 5 questions a finance analyst would ask
1. Which agencies spend the most on contracts?
2. Which companies receive the most money?
3. Are a few companies getting most of the money?
4. How has new contract spending changed by year?
5. Are there unusually large awards compared to what an agency normally spends?

### What confused me / for tomorrow
- Award Amount is the lifetime total, so how do I see what was actually spent in November?
- How do I pull smaller contracts, not just the biggest ones?

## Day 2
- Loaded 2,000 contracts into Postgres table `contracts` using pandas + SQLAlchemy
- Total: 2,000 contracts, about 733.9 billion, average about 367 million
- Top 10 recipients get 47.1% of all money (highly concentrated)
- Biggest agency: Department of Energy
- Something surprising: DoD's biggest "contractor" is the Department of Energy, a government-to-government transfer. These should be filtered out when analyzing private contractors.
- Leidos and Booz Allen are top recipients across multiple agencies
- 1 contract has no description, 2 are missing agency ID
- Windows Smart App Control blocked SQLAlchemy's compiled file; fixed by reinstalling it in pure Python mode and using the pg8000 driver
- ROUND(x, 1) needs numeric in Postgres; cast with ::numeric

### What I learned
- CTE (WITH ...): a named temporary result I can use like a table, which breaks a big query into readable steps
- Window function (ROW_NUMBER OVER PARTITION BY): ranks rows within each group without collapsing them like GROUP BY does

## Day 3
- Pulled ~3,000 contracts in 3 size bands (small <1M, medium 1M-100M, large 100M+)
- Built `agencies` table from USAspending toptier agencies API
- Wrote a reusable Python function `fetch_contracts()`
- Agencies that didn't match in the LEFT JOIN (Query 3):
- Median award: small __, medium __, large __
- Average award: small __, medium __, large __
- Government-to-government transfers found (Query 5):

### What I learned
- INNER JOIN: keeps only rows that match in both tables
- LEFT JOIN: keeps all rows from the left table, even with no match
- LEFT JOIN + IS NULL: finds rows that have no match in the other table
- Can't use WHERE on a window function result in the same SELECT, so wrap it in a CTE
- Median is better than average for skewed money data, because a few huge contracts pull the average up