DROP DATABASE IF EXISTS FastDeliveryDB;

CREATE DATABASE FastDeliveryDB;

USE FastDeliveryDB;

CREATE TABLE delivery_agents(

    agent_id INT AUTO_INCREMENT PRIMARY KEY,

    agent_name VARCHAR(50) NOT NULL UNIQUE,

    city VARCHAR(50) NOT NULL,

    vehicle_type VARCHAR(20),

    experience_years INT,

    joining_date DATE

);

INSERT INTO delivery_agents
(agent_name,city,vehicle_type,experience_years,joining_date)

VALUES

('Zepto','Hyderabad','Bike',5,'2020-01-15'),

('JioMart','Mumbai','Scooter',4,'2021-03-20'),

('Blinkit','Bangalore','Bike',6,'2019-08-10'),

('Swiggy Instamart','Chennai','Scooter',5,'2020-11-05');

CREATE TABLE staging_reviews(

    review_id INT AUTO_INCREMENT PRIMARY KEY,

    agent_id INT NOT NULL,

    rating DECIMAL(2,1),

    review_text VARCHAR(255),

    delivery_time_min INT,

    location VARCHAR(50),

    order_type VARCHAR(50),

    customer_feedback_type VARCHAR(20),

    price_range VARCHAR(20),

    discount_applied VARCHAR(5),

    product_availability VARCHAR(20),

    CONSTRAINT fk_agent
    FOREIGN KEY(agent_id)
    REFERENCES delivery_agents(agent_id)

);
ALTER TABLE staging_reviews
MODIFY COLUMN agent_id INT NULL;

SELECT
    Rating,
    review_text,
    delivery_time_min,
    location,
    order_type,
    customer_feedback_type,
    price_range,
    discount_applied,
    product_availability,
    COUNT(*) AS duplicate_count
FROM staging_reviews
GROUP BY
    Rating,
    review_text,
    delivery_time_min,
    location,
    order_type,
    customer_feedback_type,
    price_range,
    discount_applied,
    product_availability
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS Total_Rows
FROM staging_reviews;

SELECT COUNT(DISTINCT
    CONCAT(
        Rating,
        review_text,
        delivery_time_min,
        location,
        order_type,
        customer_feedback_type,
        price_range,
        discount_applied,
        product_availability
    )
) AS unique_rows
FROM staging_reviews;

TRUNCATE TABLE staging_reviews;

SELECT COUNT(*) FROM staging_reviews;

ALTER TABLE staging_reviews
ADD COLUMN agent_name VARCHAR(50);

SELECT review_id
FROM staging_reviews
LIMIT 5;


UPDATE staging_reviews
SET agent_name =
CASE
    WHEN MOD(review_id,4) = 1 THEN 'Zepto'
    WHEN MOD(review_id,4) = 2 THEN 'Blinkit'
    WHEN MOD(review_id,4) = 3 THEN 'JioMart'
    ELSE 'Swiggy Instamart'
END;

SET SQL_SAFE_UPDATES = 1;

DESCRIBE staging_reviews;

-- 1. SELECT & FILTER
SELECT
    agent_name,
    city,
    vehicle_type,
    experience_years,
    joining_date
FROM delivery_agents
ORDER BY agent_name;

SELECT
    review_id,
    agent_name,
    agent_id
FROM staging_reviews
LIMIT 20;

SELECT
    sr.agent_name AS staging_name,
    da.agent_name AS delivery_name
FROM staging_reviews sr
LEFT JOIN delivery_agents da
ON TRIM(sr.agent_name) = TRIM(da.agent_name)
WHERE da.agent_name IS NULL
LIMIT 20;

SELECT * FROM delivery_agents;

SELECT
    agent_id,
    agent_name
FROM delivery_agents;
ORDER BY agent_id ASC;

UPDATE staging_reviews sr
INNER JOIN delivery_agents da
ON sr.agent_name = da.agent_name
SET sr.agent_id = da.agent_id;

SELECT DISTINCT agent_name FROM staging_reviews;

SELECT
    review_id,
    agent_name,
    agent_id
FROM staging_reviews
LIMIT 20;

SET SQL_SAFE_UPDATES = 0;

UPDATE staging_reviews sr
INNER JOIN delivery_agents da
ON sr.agent_name = da.agent_name
SET sr.agent_id = da.agent_id;

SET SQL_SAFE_UPDATES = 1;

UPDATE staging_reviews sr
INNER JOIN delivery_agents da
ON sr.agent_name = da.agent_name
SET sr.agent_id = da.agent_id
WHERE sr.review_id > 0;






SET SQL_SAFE_UPDATES = 0;

SELECT @@SQL_SAFE_UPDATES;

UPDATE staging_reviews sr
INNER JOIN delivery_agents da
ON sr.agent_name = da.agent_name
SET sr.agent_id = da.agent_id;


SELECT
    sr.review_id,
    sr.agent_name,
    sr.agent_id AS current_agent_id,
    da.agent_id AS new_agent_id
FROM staging_reviews sr
INNER JOIN delivery_agents da
ON sr.agent_name = da.agent_name
LIMIT 20;

SELECT COUNT(*) AS total_rows
FROM staging_reviews;

SELECT COUNT(*) AS total_rows
FROM staging_reviews;


SELECT
    sr.review_id,
    da.agent_name,
    da.vehicle_type,
    sr.rating,
    sr.delivery_time_min
FROM staging_reviews sr
INNER JOIN delivery_agents da
ON sr.agent_id = da.agent_id
LIMIT 10;

SELECT
    da.agent_name,
    COUNT(*) AS total_reviews
FROM delivery_agents da
INNER JOIN staging_reviews sr
ON da.agent_id = sr.agent_id
GROUP BY da.agent_name;

SELECT agent_id
FROM staging_reviews
LIMIT 20;

SELECT
    agent_id,
    COUNT(*) AS total_reviews
FROM staging_reviews
GROUP BY agent_id
ORDER BY agent_id;

SELECT COUNT(*) AS null_agent_ids
FROM staging_reviews
WHERE agent_id IS NULL;

SHOW COLUMNS FROM staging_reviews;

# SQL Assignment: Delivery Reviews Analysis

# Q1. Retrieve Delivery Company Details (SELECT & ORDER BY)

# Business Requirement- The Operations Manager wants to view the details of all delivery companies, 
# including their city, vehicle type, experience, and joining date. Display the records in alphabetical order by company name.
SELECT
    agent_name,
    city,
    vehicle_type,
    experience_years,
    joining_date
FROM delivery_agents
ORDER BY agent_name ASC;

# Q2. Analyze Customer Reviews by Location (Aggregation)
# Business Requirement-The Regional Operations team wants to determine the number of customer reviews received from each delivery location.

SELECT
    location,
    COUNT(*) AS total_reviews
FROM staging_reviews
GROUP BY location
ORDER BY total_reviews DESC;

# Q3. Display Delivery Company and Customer Review Details (JOIN)
# Business Requirement -The Business Intelligence team wants to combine delivery company information with customer review details to analyze company performance.

SELECT
    da.agent_name,
    da.city,
    da.vehicle_type,
    sr.rating,
    sr.delivery_time_min,
    sr.location,
    sr.order_type
FROM delivery_agents da
INNER JOIN staging_reviews sr
ON da.agent_id = sr.agent_id;

# Q4. Identify Above-Average Customer Ratings (Subquery)
# Business Requirement- The Customer Experience team wants to identify customer reviews with ratings higher than the overall average rating.

SELECT
    review_id,
    agent_name,
    rating,
    location
FROM staging_reviews
WHERE rating >
(
    SELECT AVG(rating)
    FROM staging_reviews
);

# Q5. Create a Delivery Performance Summary (View)
# Business Requirement - Management requires a reusable report summarizing the total number of reviews and average customer rating for each delivery company.

DROP VIEW IF EXISTS delivery_company_summary;
SHOW FULL TABLES;

CREATE VIEW delivery_company_summary AS
SELECT
    da.agent_name,
    COUNT(sr.review_id) AS total_reviews,
    ROUND(AVG(sr.rating),2) AS average_rating
FROM delivery_agents da
INNER JOIN staging_reviews sr
ON da.agent_id = sr.agent_id
GROUP BY da.agent_name;


SELECT * FROM delivery_company_summary;


# Q6. Optimize Query Performance (Index)
# Business Requirement- To improve the speed of searching customer reviews by location, create an index on the location column.

CREATE INDEX idx_location
ON staging_reviews(location);
SHOW INDEX FROM staging_reviews;

#Q7. Compare Average Ratings by Vehicle Type
#Business Requirement-he Logistics Manager wants to compare customer satisfaction across different delivery vehicle types.

SELECT
    da.vehicle_type,
    ROUND(AVG(sr.rating),2) AS average_rating
FROM delivery_agents da
JOIN staging_reviews sr
ON da.agent_id = sr.agent_id
GROUP BY da.vehicle_type;

#Q8. Total Reviews by Delivery Company
#Business Requirement-Management wants to determine how many customer reviews each delivery company has received.

SELECT
    da.agent_name,
    COUNT(sr.review_id) AS total_reviews
FROM delivery_agents da
JOIN staging_reviews sr
ON da.agent_id = sr.agent_id
GROUP BY da.agent_name
ORDER BY total_reviews DESC;

#Q9. Identify Fast Deliveries
#Business Requirement-The Operations team wants to identify deliveries completed in less than 30 minutes

SELECT
    review_id,
    agent_name,
    delivery_time_min,
    rating,
    location
FROM staging_reviews
WHERE delivery_time_min < 30;

#Q10. Analyze Customer Feedback Categories
#Business Requirement-The Customer Success team wants to analyze customer feedback by category and determine the number of reviews in each category.

SELECT
    customer_feedback_type,
    COUNT(*) AS total_feedback,
    ROUND(AVG(rating),2) AS average_rating
FROM staging_reviews
GROUP BY customer_feedback_type
ORDER BY total_feedback DESC;

#Q11. Identify the Best Performing Delivery Company
#Business Requirement-Senior Management wants to identify the delivery company with the highest average customer rating.

SELECT
    da.agent_name,
    ROUND(AVG(sr.rating),2) AS average_rating
FROM delivery_agents da
JOIN staging_reviews sr
ON da.agent_id = sr.agent_id
GROUP BY da.agent_name
ORDER BY average_rating DESC
LIMIT 1;

#Q12. Compare Average Delivery Time by Company
#Business Requirement-The Operations team wants to compare the average delivery time for each delivery company.

SELECT
    da.agent_name,
    ROUND(AVG(sr.delivery_time_min),2) AS average_delivery_time
FROM delivery_agents da
JOIN staging_reviews sr
ON da.agent_id = sr.agent_id
GROUP BY da.agent_name
ORDER BY average_delivery_time ASC;

#Q13. Analyze Customer Reviews by Order Type
#Business Requirement-The Sales team wants to determine which order type receives the highest number of customer reviews.

SELECT
    order_type,
    COUNT(*) AS total_reviews
FROM staging_reviews
GROUP BY order_type
ORDER BY total_reviews DESC;

#Q14. Analyze Product Availability
#Business Requirement-The Inventory team wants to understand the distribution of product availability based on customer reviews

SELECT
    product_availability,
    COUNT(*) AS total_orders
FROM staging_reviews
GROUP BY product_availability;

#Q15. Analyze Discount Usage
#Business Requirement-The Marketing team wants to analyze how frequently discounts were applied to customer orders.

SELECT
    discount_applied,
    COUNT(*) AS total_orders
FROM staging_reviews
GROUP BY discount_applied;

#Q16. Compare Customer Ratings by Location
#Business Requirement-The Regional Manager wants to compare average customer ratings across different delivery locations.

SELECT
    location,
    ROUND(AVG(rating),2) AS average_rating
FROM staging_reviews
GROUP BY location
ORDER BY average_rating DESC;

#Q17. Identify the Longest Delivery Times
#Business Requirement-The Logistics team wants to identify deliveries that took the longest time to complete.

SELECT
    review_id,
    agent_name,
    delivery_time_min,
    rating,
    location
FROM staging_reviews
ORDER BY delivery_time_min DESC
LIMIT 10;

#Q18. Identify Companies Performing Above the Overall Average Rating (Subquery)
#Business Requirement-Management wants to identify delivery companies whose average customer rating is higher than the overall average rating across all reviews.

SELECT
    da.agent_name,
    ROUND(AVG(sr.rating),2) AS average_rating
FROM delivery_agents da
JOIN staging_reviews sr
ON da.agent_id = sr.agent_id
GROUP BY da.agent_name
HAVING AVG(sr.rating) >
(
    SELECT AVG(rating)
    FROM staging_reviews
);

SELECT * FROM delivery_agents;

SELECT * FROM staging_reviews;

SELECT * FROM delivery_company_summary;