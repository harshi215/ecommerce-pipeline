-- Customer dimension: one row per real customer.
-- The source has one row per order, so DISTINCT removes repeats.
DROP TABLE IF EXISTS dim_customer CASCADE;
CREATE TABLE dim_customer AS
SELECT
    ROW_NUMBER() OVER (ORDER BY customer_unique_id) AS customer_key,  -- surrogate key
    customer_unique_id,
    customer_state
FROM (
    SELECT DISTINCT customer_unique_id, customer_state
    FROM customers
) AS c;

-- Product dimension
DROP TABLE IF EXISTS dim_product CASCADE;
CREATE TABLE dim_product AS
SELECT
    product_id,
    product_category_name
FROM products;

-- Seller dimension
DROP TABLE IF EXISTS dim_seller CASCADE;
CREATE TABLE dim_seller AS
SELECT
    seller_id,
    seller_city,
    seller_state
FROM sellers;