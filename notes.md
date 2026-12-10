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