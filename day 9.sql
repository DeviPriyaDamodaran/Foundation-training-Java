-- Day 9 - set 1 Retail order fulfilment

CREATE DATABASE fulfilment_db;
USE fulfilment_db;

CREATE TABLE suppliers (supplier_id INT PRIMARY KEY, 
supplier_name VARCHAR(100), phone VARCHAR(15));

CREATE TABLE customers (customer_id INT PRIMARY KEY, 
customer_name VARCHAR(100));

CREATE TABLE products (product_id INT PRIMARY KEY, 
product_name VARCHAR(100), cost_price DECIMAL(10,2), 
selling_price DECIMAL(10,2), supplier_id INT, stock INT,
 reorder_level INT, FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id));

CREATE TABLE orders (order_id INT PRIMARY KEY AUTO_INCREMENT, 
customer_id INT, order_date DATE, status VARCHAR(20), 
FOREIGN KEY (customer_id) REFERENCES customers(customer_id));

CREATE TABLE order_items (item_id INT PRIMARY KEY AUTO_INCREMENT, 
order_id INT, product_id INT, quantity INT, 
unit_price DECIMAL(10,2), 
FOREIGN KEY (order_id) REFERENCES orders(order_id),
FOREIGN KEY (product_id) REFERENCES products(product_id));

INSERT INTO suppliers VALUES (1,'ABC Suppliers','9876543210'),(2,'XYZ Traders','9876500000');

INSERT INTO customers VALUES (1,'Arun'),(2,'Priya'),(3,'Ravi');

INSERT INTO products VALUES (101,'Laptop',40000,50000,1,10,5),
(102,'Mouse',300,500,2,3,5),(103,'Keyboard',700,1000,1,20,5);

INSERT INTO orders (customer_id,order_date,status) 
VALUES (1,'2026-12-10','Pending'),(2,'2026-12-20','Pending'),
(3,'2026-12-15','Completed');

INSERT INTO order_items (order_id,product_id,quantity,unit_price) 
VALUES (1,101,1,50000),(2,102,2,500),(3,103,1,1000);

-- crreating two views
CREATE VIEW vw_order_summary AS SELECT o.order_id,c.customer_name,o.order_date,
o.status,p.product_name,oi.quantity,oi.unit_price,
(oi.quantity * oi.unit_price) 
AS total_amount FROM orders o
 JOIN customers c ON o.customer_id=c.customer_id 
 JOIN order_items oi ON o.order_id=oi.order_id
 JOIN products p ON oi.product_id=p.product_id;
 
 SELECT * FROM vw_order_summary;
 
 CREATE VIEW vw_low_stock AS SELECT product_id,product_name,
 stock,reorder_level FROM products WHERE stock < reorder_level;
 
 SELECT * FROM vw_low_stock;
 
 -- updatable view with check option
 CREATE VIEW vw_available_products AS SELECT product_id,product_name,stock 
 FROM products WHERE stock > 0 WITH CHECK OPTION;
 UPDATE vw_available_products SET stock=15 WHERE product_id=101;
 
 -- 2. stored procedure - sp_place_order
 
DELIMITER //

CREATE PROCEDURE sp_place_order(IN p_customer_id INT, IN p_product_id INT, IN p_quantity INT, OUT p_order_no INT)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_stock = NULL;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT stock,selling_price INTO v_stock,v_price
    FROM products WHERE product_id=p_product_id FOR UPDATE;
    IF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Product not found';
    END IF;

    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Quantity must be greater than zero';
    END IF;

    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT='Insufficient stock';
    END IF;

    INSERT INTO orders (customer_id,order_date,status)
    VALUES (p_customer_id,CURDATE(),'Pending');
    SET p_order_no = LAST_INSERT_ID();

    INSERT INTO order_items (order_id,product_id,quantity,unit_price) 
    VALUES (p_order_no,p_product_id,p_quantity,v_price);

    UPDATE products SET stock=stock-p_quantity 
    WHERE product_id=p_product_id;

    COMMIT;
END //

DELIMITER ;
CALL sp_place_order(1,101,2,@order_no);
SELECT @order_no;

-- 3. Stored function fn_order_total_with_tax

DELIMITER //

CREATE FUNCTION fn_order_total_with_tax(p_order_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2);

    SELECT COALESCE(SUM(quantity*unit_price),0)*1.18 
    INTO v_total FROM order_items WHERE order_id=p_order_id;

    RETURN v_total;
END //

DELIMITER ;

SELECT order_id,fn_order_total_with_tax(order_id)
 AS total_with_tax FROM orders;
