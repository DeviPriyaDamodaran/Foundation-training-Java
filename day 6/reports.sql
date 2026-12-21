-- assinment day 6 - set 1 Retails Sales Reporting

CREATE DATABASE retail_sales;
USE retail_sales;
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50)
);
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100),
    category VARCHAR(50)
);
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    payment_status VARCHAR(20),
    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);
CREATE TABLE order_items (
    item_id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    unit_price DECIMAL(10,2),
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id),
    FOREIGN KEY (product_id)
    REFERENCES products(product_id)
);

INSERT INTO customers VALUES
(1, 'Arun', 'Chennai'),(2, 'Priya', 'Bangalore'),(3, 'Ravi', 'Chennai'),
(4, 'Divya', 'Mumbai'),(5, 'Kiran', 'Bangalore'),(6, 'Meena', 'Delhi');

INSERT INTO products VALUES
(101, 'Laptop', 'Electronics'),(102, 'Mobile', 'Electronics'),(103, 'Shirt', 'Clothing'),
(104, 'Table', 'Furniture'),(105, 'Shoes', 'Footwear');

INSERT INTO orders VALUES
(201, 1, '2026-01-05', 'Paid'),
(202, 1, '2026-01-10', 'Paid'),
(203, 1, '2026-02-05', 'Pending'),
(204, 1, '2026-02-15', 'Paid'),
(205, 2, '2026-01-12', 'Paid'),
(206, 2, '2026-02-18', 'Pending'),
(207, 3, '2026-03-01', 'Paid'),
(208, 3, '2026-03-10', 'Paid'),
(209, 4, '2026-03-15', 'Pending'),
(210, 5, '2026-03-20', 'Paid');

INSERT INTO order_items VALUES
(1, 201, 101, 1, 50000),
(2, 201, 102, 2, 15000),
(3, 202, 103, 3, 1000),
(4, 203, 101, 1, 50000),
(5, 204, 104, 2, 5000),
(6, 205, 102, 1, 15000),
(7, 206, 105, 2, 2000),
(8, 207, 101, 1, 50000),
(9, 208, 103, 2, 1000),
(10, 209, 104, 1, 5000),
(11, 210, 105, 3, 2000);

-- 1. Top 5 by revenue
SELECT
    p.product_id,
    UPPER(p.product_name) AS product_name,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM products p
INNER JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- month wise sales
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS monthly_sales
FROM orders o
INNER JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- customer with more than 3 orders
SELECT
    c.customer_id,
    CONCAT(UPPER(c.customer_name), ' - ', c.city) AS customer_details,
    COUNT(o.order_id) AS total_orders
FROM customers c
INNER JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.city
HAVING COUNT(o.order_id) > 3;

-- avg basket value per day
SELECT
    c.city,
    ROUND(
        SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_basket_value
FROM customers c
INNER JOIN orders o
ON c.customer_id = o.customer_id
INNER JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY c.city;

-- orders without payment
SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.payment_status
FROM orders o
LEFT JOIN orders paid
ON o.order_id = paid.order_id
AND paid.payment_status = 'Paid'
WHERE paid.order_id IS NULL;

-- customers with no order
SELECT
    c.customer_id,
    UPPER(c.customer_name) AS customer_name,
    c.city
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- prdt category revenue
SELECT
    p.category,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price) * 100 /
        (SELECT SUM(quantity * unit_price)
         FROM order_items),
        2
    ) AS revenue_percentage
FROM products p
INNER JOIN order_items oi
ON p.product_id = oi.product_id
GROUP BY p.category;

-- highest sales in day
SELECT
    o.order_date,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS daily_sales
FROM orders o
INNER JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY o.order_date
ORDER BY daily_sales DESC
LIMIT 1;

-- 3. NULL behaviour
SELECT
    COUNT(*) AS total_rows,
    COUNT(unit_price) AS price_count,
    SUM(unit_price) AS total_price,
    AVG(unit_price) AS average_price
FROM order_items;

-- 4. Difference between HAVING and WHERE
-- WHERE - WHERE Clause is used to filter the records from the table or used while joining more than one table.
-- HAVING - HAVING Clause is used to filter the records from the groups based on the given condition in the HAVING Clause. It is applied after the grouping and aggregation of data.