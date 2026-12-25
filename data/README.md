# Data Sources

The Cohort Analysis Dashboard uses the following synthetic data sources:

| File | Description |
|------|-------------|
| customers.csv | Customer master: customer_id, signup_date, channel, plan, country (4,000 customers) |
| activity.csv | Monthly customer activity: activity_id, customer_id, activity_date, revenue (14,887 records) |

Channels: Email, Organic, Paid Search, Referral, Social. Plans: Basic, Premium, Pro. Countries: Germany, India, UAE, UK, USA. Dates run from January 2025 to November 2026.

> **Note**: These 2 CSV files are included in this folder and feed the Power BI semantic model in `pbip/`.
