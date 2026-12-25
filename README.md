# 👥 Cohort Analysis Dashboard

> Interactive Power BI dashboard analyzing customer cohort retention and revenue across executive KPIs, the cohort retention matrix, segment & channel performance, and revenue, LTV & churn.

## 🎯 Project Objectives

### Part 1 — Executive Overview
- Track headline KPIs: **Total Customers**, **Month 1 Retention %**, **Month 3 Retention %**, **Month 1 Churn %**, **Total Revenue**, and **ARPU**
- Compare **Total Revenue by Cohort Month**
- Follow the **overall retention curve** across months since signup (Months 0–22)
- Compare **Month 3 Retention %** by acquisition **channel** and by **plan**

### Part 2 — Cohort Retention Matrix
- Read the **Monthly Cohort Retention Heatmap** (Cohort Month × Month Index)
- Track **Month 1, 3, 6, and 12 Retention %** for cohorts old enough to have reached each point
- Compare **retention decay curves by acquisition channel**

### Part 3 — Segment & Channel Analysis
- Compare **Month 1 vs Month 3 Retention % by Channel**
- Compare **Month 3 Retention % by Country** and **Customer LTV by Plan**
- Review **Repeat Customer Rate %** and **Avg Active Months**
- Summarize segment performance in a **Channel × Plan** table

### Part 4 — Revenue, LTV & Churn
- Track **Total Revenue**, **ARPU**, **Customer LTV**, **Active Customer-Months**, and **Month 1 Churn %**
- Follow the **Monthly Revenue Trend** by activity month
- Analyze **Cumulative Churn Rate % by Month Index** and **Total Revenue by Country**
- Review the **Cohort Revenue & Retention Scorecard**

## 🛠️ Tools & Technologies

| Tool | Purpose |
|------|--------|
| **Power BI Desktop** | Dashboard design, interactive visualizations |
| **DAX** | 16 calculated measures & KPIs |
| **Power Query (M)** | Data cleaning & transformation from CSV |
| **SQL (MySQL)** | Cohort views & KPI validation queries |

## 📁 Project Structure

```
├── reports/
│   ├── Cohort_Analysis_Dashboard.pbix         # Main 4-page Power BI dashboard (data included)
│   └── Cohort_Analysis.pbix                   # Earlier Power BI file (MySQL-view version, 1 built page)
├── pbip/
│   ├── Cohort_Analysis_Dashboard.pbip         # Power BI Project — the 4-page dashboard
│   ├── Cohort_Analysis_Dashboard.Report/      # Report definition (4 pages, 47 visuals)
│   └── Cohort_Analysis_Dashboard.SemanticModel/  # Semantic model (3 tables, 16 measures)
├── data/
│   ├── customers.csv
│   ├── activity.csv
│   └── README.md                              # Data source documentation
├── sql/
│   └── cohort_queries.sql                     # MySQL schema, cohort views & KPI validation queries
├── docs/
│   ├── Cohort_Retention_Project_Guide.docx    # Project guide
│   └── Customer_Cohort_Retention_Project_Documentation.docx
├── assets/                                    # Dashboard screenshots
├── .gitignore
├── LICENSE
└── README.md
```

## 📊 Data Sources

| Dataset | Description |
|---------|-------------|
| customers.csv | Customer master: customer_id, signup_date, channel, plan, country (4,000 customers) |
| activity.csv | Monthly customer activity: activity_id, customer_id, activity_date, revenue (14,887 records) |

Relationship: `activity[customer_id]` → `customers[customer_id]` (many-to-one). Customers are grouped into cohorts by **signup month**. **Month Index** is the number of months between the cohort month and the activity month (0 = signup month).

## 📥 View the Dashboard

The 4-page `.pbix` file is fully built, contains the loaded data, and is included in this repo — download it directly:

[**Download Cohort_Analysis_Dashboard.pbix →**](https://github.com/itahir07/cohort-analysis-dashboard/raw/main/reports/Cohort_Analysis_Dashboard.pbix)

The Power BI Project (`.pbip`) files are also included in `pbip/`.

Open with [Power BI Desktop](https://powerbi.microsoft.com/desktop/) (free) to explore all visuals and filters.

## 🖼️ Dashboard Previews

### Executive Overview
![Executive Overview](assets/executive-overview.png)

### Cohort Retention Matrix
![Cohort Retention Matrix](assets/cohort-retention-matrix.png)

### Segment & Channel Analysis
![Segment & Channel Analysis](assets/segment-channel-analysis.png)

### Revenue, LTV & Churn
![Revenue, LTV & Churn](assets/revenue-ltv-churn.png)

## ✅ Verified KPIs

Checked in Power BI Desktop against `customers.csv` and `activity.csv`:

| KPI | Value |
|-----|------:|
| Total Customers | 4,000 |
| Month 1 Retention % | 54.7% |
| Month 3 Retention % | 40.4% |
| Month 6 Retention % | 25.4% |
| Month 12 Retention % | 10.6% |
| Month 1 Churn % | 45.3% |
| Total Revenue | $389,387 |
| ARPU (Monthly) | $26.16 |
| Customer LTV | $97.35 |
| Active Customer-Months | 14,887 |
| Avg Active Months | 3.7 |
| Repeat Customer Rate % | 52.1% |

Month 1/3/6/12 retention only counts customers whose cohort is old enough to have reached that month, so recent cohorts do not drag the rate down.

## 🚀 Getting Started

1. Download `reports/Cohort_Analysis_Dashboard.pbix`
2. Open with [Power BI Desktop](https://powerbi.microsoft.com/desktop/)
3. Refresh data connections if prompted
4. Use the channel, plan, country, and cohort slicers to explore all 4 pages

If you open the `.pbip` project instead, the model reads the CSVs from `C:\Users\tohir\OneDrive\Desktop\TAHIR_CV\Cohort_Analysis\`. If Power BI shows **Some of the tables have incomplete or no data**, click **Refresh now**. Copy `data/customers.csv` and `data/activity.csv` to that folder first if they are not already there, or update the paths in Power Query.

## 📝 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
