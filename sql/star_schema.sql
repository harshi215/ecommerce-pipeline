-- Customer dimension: one row per customer.
-- Simple version: the ROW_NUMBER() version crashed the server on this machine.
DROP TABLE IF EXISTS dim_customer CASCADE;
CREATE TABLE dim_customer AS
SELECT DISTINCT
    customer_unique_id,
    customer_state
FROM customers;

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

-- Fact table: one row per item in an order
DROP TABLE IF EXISTS fact_order_items CASCADE;
CREATE TABLE fact_order_items AS
SELECT
    i.order_id,
    i.order_item_id,
    i.product_id,
    i.seller_id,
    c.customer_unique_id,
    o.order_purchase_timestamp::timestamp AS ordered_at,
    i.price,
    i.freight_value
FROM order_items AS i
JOIN orders AS o
    ON i.order_id = o.order_id
JOIN customers AS c
    ON o.customer_id = c.customer_id;