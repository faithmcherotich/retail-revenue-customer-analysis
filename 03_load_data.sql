USE phh_analytics_dev;

-- NOTE:
-- Data was loaded using MySQL Command Line (CMD) instead of Workbench
-- due to LOAD DATA LOCAL INFILE reliability issues on Windows + MAMP

-- Steps used:

-- cd C:\MAMP\bin\mysql\bin
-- mysql -u root -p
-- USE phh_analytics_dev;

LOAD DATA LOCAL INFILE 'C:/Users/faith/Desktop/end-to-end-retail-analytics/data/raw/online_retail_2010_2011_raw.csv'
INTO TABLE online_retail_raw
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(InvoiceNo, StockCode, Description, Quantity, InvoiceDate, UnitPrice, CustomerID, Country);