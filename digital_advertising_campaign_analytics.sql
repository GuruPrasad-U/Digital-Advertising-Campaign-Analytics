
-- =========================================================
-- PROJECT: Digital Advertising & Campaign Performance Analytics
-- LEVEL: Intermediate
-- DATABASE: MySQL
-- =========================================================

CREATE DATABASE IF NOT EXISTS digital_ads_analytics;
USE digital_ads_analytics;

-- =========================================================
-- DIMENSION TABLES
-- =========================================================

CREATE TABLE dim_platform (
    platform_id INT PRIMARY KEY,
    platform_name VARCHAR(50),
    ad_type VARCHAR(50)
);

CREATE TABLE dim_campaign (
    campaign_id INT PRIMARY KEY,
    campaign_name VARCHAR(100),
    campaign_goal VARCHAR(50),
    industry_type VARCHAR(50),
    target_audience VARCHAR(100)
);

CREATE TABLE dim_region (
    region_id INT PRIMARY KEY,
    region_name VARCHAR(50),
    country_name VARCHAR(50)
);

CREATE TABLE dim_device (
    device_id INT PRIMARY KEY,
    device_type VARCHAR(50),
    operating_system VARCHAR(50)
);

CREATE TABLE dim_customer_segment (
    segment_id INT PRIMARY KEY,
    age_group VARCHAR(50),
    gender VARCHAR(20),
    customer_segment VARCHAR(50)
);

-- =========================================================
-- FACT TABLE
-- =========================================================

CREATE TABLE fact_ad_performance (
    ad_id BIGINT PRIMARY KEY,
    ad_date DATE,
    platform_id INT,
    campaign_id INT,
    region_id INT,
    device_id INT,
    segment_id INT,
    impressions BIGINT,
    clicks BIGINT,
    conversions BIGINT,
    ad_spend DECIMAL(12,2),
    revenue_generated DECIMAL(12,2),
    engagement_rate DECIMAL(5,2),
    bounce_rate DECIMAL(5,2),
    avg_watch_time_seconds INT,
    campaign_status VARCHAR(50),
    FOREIGN KEY(platform_id) REFERENCES dim_platform(platform_id),
    FOREIGN KEY(campaign_id) REFERENCES dim_campaign(campaign_id),
    FOREIGN KEY(region_id) REFERENCES dim_region(region_id),
    FOREIGN KEY(device_id) REFERENCES dim_device(device_id),
    FOREIGN KEY(segment_id) REFERENCES dim_customer_segment(segment_id)
);

-- =========================================================
-- MASTER DATA
-- =========================================================

INSERT INTO dim_platform VALUES
(1,'Instagram','Video Ads'),
(2,'Facebook','Carousel Ads'),
(3,'YouTube','Skippable Ads'),
(4,'LinkedIn','Sponsored Ads'),
(5,'Google Ads','Search Ads');

INSERT INTO dim_campaign VALUES
(1,'Summer Fashion Blast','Brand Awareness','Fashion','18-30'),
(2,'Tech Festival Deals','Sales Conversion','Electronics','20-40'),
(3,'Fitness Campaign','Lead Generation','Health','25-45'),
(4,'Luxury Cars Campaign','Premium Leads','Automobile','30-50');

INSERT INTO dim_region VALUES
(1,'South India','India'),
(2,'North India','India'),
(3,'West India','India'),
(4,'East India','India');

INSERT INTO dim_device VALUES
(1,'Mobile','Android'),
(2,'Mobile','iOS'),
(3,'Desktop','Windows'),
(4,'Tablet','iPadOS');

INSERT INTO dim_customer_segment VALUES
(1,'18-24','Male','Students'),
(2,'25-34','Female','Working Professionals'),
(3,'35-44','Male','Business Owners'),
(4,'45-54','Female','Premium Customers');

-- =========================================================
-- FACT TABLE DATA GENERATION
-- =========================================================

DELIMITER $$

CREATE PROCEDURE generate_ad_campaign_data()
BEGIN

    DECLARE i BIGINT DEFAULT 1;

    WHILE i <= 1000000 DO

        INSERT INTO fact_ad_performance
        VALUES(
            i,
            DATE_ADD('2020-01-01', INTERVAL FLOOR(RAND()*2200) DAY),
            FLOOR(1 + RAND()*5),
            FLOOR(1 + RAND()*4),
            FLOOR(1 + RAND()*4),
            FLOOR(1 + RAND()*4),
            FLOOR(1 + RAND()*4),
            FLOOR(1000 + RAND()*1000000),
            FLOOR(100 + RAND()*50000),
            FLOOR(10 + RAND()*5000),
            ROUND(1000 + RAND()*500000,2),
            ROUND(5000 + RAND()*1000000,2),
            ROUND(1 + RAND()*100,2),
            ROUND(1 + RAND()*90,2),
            FLOOR(5 + RAND()*300),
            ELT(FLOOR(1 + RAND()*3),
                'Active',
                'Paused',
                'Completed'
            )
        );

        SET i = i + 1;

    END WHILE;

END$$

DELIMITER ;

-- =========================================================
-- EXECUTE PROCEDURE
-- =========================================================

CALL generate_ad_campaign_data();

-- =========================================================
-- ANALYTICAL QUERIES
-- =========================================================

-- Total Ad Spend
SELECT SUM(ad_spend) AS total_ad_spend
FROM fact_ad_performance;

-- Total Revenue
SELECT SUM(revenue_generated) AS total_revenue
FROM fact_ad_performance;

-- Platform Performance
SELECT p.platform_name,
       SUM(f.revenue_generated) AS revenue
FROM fact_ad_performance f
JOIN dim_platform p
ON f.platform_id = p.platform_id
GROUP BY p.platform_name
ORDER BY revenue DESC;

-- Campaign-wise Conversion Analysis
SELECT c.campaign_name,
       SUM(f.conversions) AS total_conversions
FROM fact_ad_performance f
JOIN dim_campaign c
ON f.campaign_id = c.campaign_id
GROUP BY c.campaign_name;

-- Region-wise Ad Spend
SELECT r.region_name,
       SUM(f.ad_spend) AS total_spend
FROM fact_ad_performance f
JOIN dim_region r
ON f.region_id = r.region_id
GROUP BY r.region_name;

