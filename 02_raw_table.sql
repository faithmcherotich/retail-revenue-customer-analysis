USE phh_analytics_dev;

DROP TABLE IF EXISTS online_retail_raw;

CREATE TABLE online_retail_raw (
  InvoiceNo   TEXT,
  StockCode   TEXT,
  Description TEXT,
  Quantity    TEXT,
  InvoiceDate TEXT,
  UnitPrice   TEXT,
  CustomerID  TEXT,
  Country     TEXT
);