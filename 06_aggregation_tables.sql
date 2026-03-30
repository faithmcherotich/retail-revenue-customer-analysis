USE phh_analytics_dev;

DROP TABLE IF EXISTS agg_monthly_revenue;

CREATE TABLE agg_monthly_revenue AS
SELECT
  DATE_FORMAT(invoice_dt, '%Y-%m-01') AS month_start,
  country,
  COUNT(DISTINCT invoice_no) AS orders,
  COUNT(DISTINCT customer_id) AS customers,
  SUM(invoice_revenue) AS revenue,
  AVG(invoice_revenue) AS avg_order_value
FROM fact_invoices
GROUP BY DATE_FORMAT(invoice_dt, '%Y-%m-01'), country;

ALTER TABLE agg_monthly_revenue
  ADD INDEX idx_month (month_start),
  ADD INDEX idx_month_country (country);

DROP TABLE IF EXISTS agg_country_performance;

CREATE TABLE agg_country_performance AS
SELECT
  country,
  COUNT(DISTINCT invoice_no) AS orders,
  COUNT(DISTINCT customer_id) AS customers,
  SUM(invoice_revenue) AS revenue,
  AVG(invoice_revenue) AS avg_order_value
FROM fact_invoices
GROUP BY country;

CREATE INDEX idx_country_revenue
  ON agg_country_performance (revenue);

DROP TABLE IF EXISTS agg_product_performance;

CREATE TABLE agg_product_performance AS
SELECT
  stock_code,
  MAX(description) AS description,
  SUM(quantity) AS units_sold,
  SUM(line_total) AS revenue,
  COUNT(DISTINCT invoice_no) AS orders
FROM vw_valid_sales
GROUP BY stock_code;

CREATE INDEX idx_product_revenue
  ON agg_product_performance (revenue);

DROP TABLE IF EXISTS agg_customer_value;

CREATE TABLE agg_customer_value AS
SELECT
  customer_id,
  COUNT(DISTINCT invoice_no) AS orders,
  SUM(invoice_revenue) AS revenue,
  AVG(invoice_revenue) AS avg_order_value,
  MIN(invoice_dt) AS first_purchase_dt,
  MAX(invoice_dt) AS last_purchase_dt
FROM fact_invoices
GROUP BY customer_id;

ALTER TABLE agg_customer_value
  ADD PRIMARY KEY (customer_id),
  ADD INDEX idx_customer_revenue (revenue);