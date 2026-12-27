USE retailer_db;
SELECT * FROM product_price;

UPDATE product_price
SET price = 17000
WHERE product_id = 101;
 
SELECT * FROM product_price;
SELECT * FROM price_audit;

-- Pitfalls note
-- 1. Hidden logic
-- Triggers execute automatically in the background.updating one table also inserts data into another table. This can make debugging and maintenance difficult.
-- 2. Cascading effects
-- One trigger can cause changes that activate other triggers on other tables. This can create unexpected dependencies, increase execution time and make errors difficult to identify.
