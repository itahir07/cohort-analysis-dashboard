-- Customer Cohort Retention & Revenue Analytics
-- MySQL setup and KPI validation queries (from docs/Cohort_Retention_Project_Guide.docx)
-- Sections 2-5 of the project guide: schema, CSV import, cohort views, and validation queries.

-- 2. Create database and tables in MySQL Workbench
CREATE DATABASE cohort_project;
USE cohort_project;

CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  signup_date DATE,
  channel VARCHAR(30),
  plan VARCHAR(20),
  country VARCHAR(30)
);
CREATE TABLE activity (
  activity_id INT PRIMARY KEY,
  customer_id INT,
  activity_date DATE,
  revenue DECIMAL(10,2),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE INDEX idx_act_cust ON activity(customer_id, activity_date);
-- 3. Import the CSV files
-- Easiest: in the Navigator, right-click the table under Schemas > Table Data Import Wizard > choose the CSV > Use existing table > Next > finish. Do customers first, then activity.
-- Faster alternative (needs local_infile enabled):
LOAD DATA LOCAL INFILE 'C:/path/customers.csv' INTO TABLE customers
FIELDS TERMINATED BY ',' IGNORE 1 LINES;
LOAD DATA LOCAL INFILE 'C:/path/activity.csv' INTO TABLE activity
FIELDS TERMINATED BY ',' IGNORE 1 LINES;
-- Check the load:
SELECT COUNT(*) FROM customers;   -- 4000
SELECT COUNT(*) FROM activity;    -- 14887
-- 4. Core cohort query (create as a view)
-- Logic: cohort month = month of signup. Month index = number of months between the cohort month and the activity month (0 = signup month). Retention = distinct active customers in that month index divided by cohort size.
CREATE OR REPLACE VIEW vw_cohort_activity AS
SELECT
  c.customer_id, c.channel, c.plan, c.country,
  DATE_FORMAT(c.signup_date,'%Y-%m-01') AS cohort_month,
  TIMESTAMPDIFF(MONTH,
     DATE_FORMAT(c.signup_date,'%Y-%m-01'),
     DATE_FORMAT(a.activity_date,'%Y-%m-01')) AS month_index,
  a.revenue
FROM customers c
JOIN activity a ON a.customer_id = c.customer_id;

CREATE OR REPLACE VIEW vw_cohort_retention AS
SELECT
  r.cohort_month, r.channel, r.plan, r.country, r.month_index,
  r.active_customers, s.cohort_size,
  ROUND(r.active_customers*100.0/s.cohort_size,2) AS retention_pct,
  r.revenue
FROM (
  SELECT cohort_month, channel, plan, country, month_index,
         COUNT(DISTINCT customer_id) AS active_customers,
         SUM(revenue) AS revenue
  FROM vw_cohort_activity
  GROUP BY cohort_month, channel, plan, country, month_index
) r
JOIN (
  SELECT DATE_FORMAT(signup_date,'%Y-%m-01') AS cohort_month,
         channel, plan, country, COUNT(*) AS cohort_size
  FROM customers
  GROUP BY 1,2,3,4
) s
ON r.cohort_month=s.cohort_month AND r.channel=s.channel
AND r.plan=s.plan AND r.country=s.country;
-- Note: cohort_size is repeated on each row at the channel/plan/country grain, so in Power BI always compute retention with DAX measures (section 7) rather than averaging retention_pct.
-- 5. KPI queries (for validation in Workbench)
-- 5.1 Classic cohort table (cohort x month)
SELECT cohort_month, month_index,
       SUM(active_customers) AS active,
       ROUND(SUM(active_customers)*100.0/
         MAX(SUM(active_customers)) OVER (PARTITION BY cohort_month),2) AS retention_pct
FROM vw_cohort_retention
GROUP BY cohort_month, month_index
ORDER BY cohort_month, month_index;
-- Month 0 is always the largest, so the window MAX equals the cohort size.
-- 5.2 Month-1, Month-3, Month-6 retention
SELECT month_index,
  ROUND(SUM(active_customers)*100.0/
   (SELECT COUNT(*) FROM customers c
    WHERE DATE_FORMAT(c.signup_date,'%Y-%m-01') <= DATE_SUB(
      (SELECT MAX(DATE_FORMAT(activity_date,'%Y-%m-01')) FROM activity),
      INTERVAL month_index MONTH)),2) AS retention_pct
FROM vw_cohort_retention
WHERE month_index IN (1,3,6,12)
GROUP BY month_index;
-- This counts only cohorts old enough to have reached that month, which avoids understating retention.
-- 5.3 Churn rate month over month
SELECT cohort_month, month_index,
  100 - ROUND(active*100.0/LAG(active) OVER (PARTITION BY cohort_month ORDER BY month_index),2) AS churn_pct
FROM (SELECT cohort_month, month_index, SUM(active_customers) AS active
      FROM vw_cohort_retention GROUP BY 1,2) t;
-- 5.4 Retention by channel (Month-3)
SELECT channel,
  ROUND(SUM(CASE WHEN month_index=3 THEN active_customers END)*100.0/
        SUM(CASE WHEN month_index=0 THEN active_customers END),2) AS m3_retention_pct
FROM vw_cohort_retention
GROUP BY channel ORDER BY m3_retention_pct DESC;
-- 5.5 Revenue per cohort and average revenue per active customer
SELECT cohort_month, month_index, SUM(revenue) AS revenue,
       ROUND(SUM(revenue)/SUM(active_customers),2) AS arpu
FROM vw_cohort_retention GROUP BY 1,2 ORDER BY 1,2;
