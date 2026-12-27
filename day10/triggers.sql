CREATE DATABASE IF NOT EXISTS retailer_db;

USE retailer_db;

CREATE TABLE product_price (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    cost DECIMAL(10,2) NOT NULL,
    price DECIMAL(10,2) NOT NULL
);

CREATE TABLE price_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    changed_by VARCHAR(100),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id)
        REFERENCES product_price(product_id)
);

INSERT INTO product_price VALUES
(101, 'Mobile', 10000, 15000),
(102, 'Tablet', 15000, 20000),
(103, 'Smart Watch', 3000, 5000),
(104, 'Earbuds', 1000, 2000);

-- BEFORE UPDATE trigger
DELIMITER //

CREATE TRIGGER trg_before_price_update
BEFORE UPDATE ON product_price
FOR EACH ROW
BEGIN

    IF NEW.price < NEW.cost THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Price cannot be below cost';

    END IF;

END //

DELIMITER ;

-- AFTER UPDATE trigger
DELIMITER //

CREATE TRIGGER trg_after_price_update
AFTER UPDATE ON product_price
FOR EACH ROW
BEGIN

    IF OLD.price <> NEW.price THEN

        INSERT INTO price_audit
        (
            product_id,
            old_price,
            new_price,
            changed_by,
            changed_at
        )
        VALUES
        (
            OLD.product_id,
            OLD.price,
            NEW.price,
            USER(),
            NOW()
        );

    END IF;

END //
DELIMITER ;