
USE Retail;

INSERT INTO Supplier VALUES
(1, 'ABC Traders', '9876500001'),
(2, 'XYZ Suppliers', '9876500002'),
(3, 'Global Tech', '9876500003'),
(4, 'Smart Distributors', '9876500004'),
(5, 'Prime Supplies', '9876500005'),
(6, 'Digital World', '9876500006'),
(7, 'Metro Traders', '9876500007'),
(8, 'NextGen Supplies', '9876500008'),
(9, 'Elite Products', '9876500009'),
(10, 'Universal Traders', '9876500010'); 

INSERT INTO Category VALUES
(1, 'Electronics'),
(2, 'Accessories'),
(3, 'Furniture'),
(4, 'Stationery'),
(5, 'Appliances'),
(6, 'Clothing'),
(7, 'Footwear'),
(8, 'Sports'),
(9, 'Books'),
(10, 'Home Decor'); 

INSERT INTO Warehouse VALUES
(1, 'Chennai Warehouse'),
(2, 'Bangalore Warehouse'),
(3, 'Mumbai Warehouse'),
(4, 'Delhi Warehouse'),
(5, 'Hyderabad Warehouse'),
(6, 'Kochi Warehouse'),
(7, 'Pune Warehouse'),
(8, 'Kolkata Warehouse'),
(9, 'Coimbatore Warehouse'),
(10, 'Jaipur Warehouse');
 
INSERT INTO Product VALUES
('P101', 'Laptop', 1, 1),
('P102', 'Mouse', 2, 2),
('P103', 'Keyboard', 2, 2),
('P104', 'Office Chair', 3, 3),
('P105', 'Notebook', 4, 4),
('P106', 'Mixer', 5, 5),
('P107', 'T Shirt', 6, 6),
('P108', 'Shoes', 7, 7),
('P109', 'Football', 8, 8),
('P110', 'Novel', 9, 9);
 

INSERT INTO Inventory
(inventory_id, SKU, warehouse_id, quantity, reorder_level)
VALUES
(1, 'P101', 1, 50, 10),
(2, 'P102', 1, 100, 20),
(3, 'P103', 2, 75, 15),
(4, 'P104', 3, 30, 5),
(5, 'P105', 4, 200, 30),
(6, 'P106', 5, 40, 10),
(7, 'P107', 6, 90, 20),
(8, 'P108', 7, 60, 15),
(9, 'P109', 8, 45, 10),
(10, 'P110', 9, 120, 25);
 
SELECT * FROM Supplier;
SELECT * FROM Category;
SELECT * FROM Warehouse;
SELECT * FROM Product;
SELECT * FROM Inventory;


INSERT INTO Product
VALUES ('P101', 'Tablet', 1, 1);

INSERT INTO Product
VALUES ('P111', 'Smart Watch', 99, 1);

INSERT INTO Inventory
(inventory_id, SKU, warehouse_id, quantity, reorder_level)
VALUES
(11, 'P101', 10, -5, 10);

INSERT INTO Inventory
(inventory_id, SKU, warehouse_id, quantity, reorder_level)
VALUES
(11, 'P101', 10, 10, 10);

SELECT * FROM Supplier
WHERE supplier_id = 2;

UPDATE Supplier
SET supplier_phone = '9999900002'
WHERE supplier_id = 2;


SELECT * FROM Product
WHERE SKU = 'P110';

SELECT * FROM Inventory
WHERE SKU = 'P110';

DELETE FROM Inventory
WHERE SKU = 'P110';

DELETE FROM Product
WHERE SKU = 'P110';

SELECT * FROM Product
WHERE SKU = 'P110';

SELECT * FROM Inventory
WHERE SKU = 'P110';

SHOW DATABASES;

USE information_schema;

SHOW TABLES;

SELECT
    TABLE_NAME,
    ENGINE,
    TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'RetailDB';



