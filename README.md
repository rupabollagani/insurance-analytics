# Insurance Analytics

A group data analytics project that turns insurance policy data into business insights using **Excel, MySQL, Power BI and Tableau**.

## Objective
Analyze customer, policy, claim and payment data, answer key business KPI questions, and present the findings through reports and dashboards.

## Dataset
Five linked tables of 5,000 rows each, joined on Customer ID and Policy ID:
Customer Information, Policy Details, Claims, Payment History and Additional Fields.

## Key metrics

| Metric | Value |
|---|---|
| Total customers | 5,000 |
| Total policies | 5,000 |
| Total claim amount | 251.38M |
| Average coverage per policy | 254.6K |
| Average premium per policy | 1.05K |
| Active policies | 33.6% |

## Insights
- Only about a third of policies are active; the rest have lapsed or been terminated.
- Average premium per policy changed by about -1.9% a year on average (by policy start year).
- About 49.7% of payments fail.

## Repository contents

| File | Description |
|---|---|
| `Insurance__Analytics__Excel.xlsx` | Data, formulas and pivot tables |
| `Insurance_Analytics_SQL.sql` | MySQL queries for the KPI questions (Q2–Q22) |
| `Insurance__Analytics__PowerBI.pbix` | Power BI report |
| `Insurance__Analytics_Tableau.twbx` | Tableau workbook |
| `Insurance_Analytics_PPT.pptx` | Project presentation |

## How to use
1. Open the Excel, Power BI or Tableau file in its application.
2. For SQL, load the five tables into MySQL 8.0+ as `customers`, `policies`, `claims` and so on, matching the column names in the script (for example `customer_id`), then run the queries.
