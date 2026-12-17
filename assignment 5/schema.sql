-- Assignment 5

CREATE DATABASE IF NOT EXISTS Retail;

USE Retail;

-- 1. SUPPLIER TABLE
CREATE TABLE Supplier (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    supplier_phone VARCHAR(15) NOT NULL UNIQUE
) ENGINE = InnoDB;

-- 2. CATEGORY TABLE
CREATE TABLE Category (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

-- 3. WAREHOUSE TABLE
CREATE TABLE Warehouse (
    warehouse_id INT PRIMARY KEY,
    warehouse_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

-- 4. PRODUCT TABLE
CREATE TABLE Product (
    SKU VARCHAR(20) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    supplier_id INT NOT NULL,

    CONSTRAINT fk_product_category
    FOREIGN KEY (category_id)
    REFERENCES Category(category_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

    CONSTRAINT fk_product_supplier
    FOREIGN KEY (supplier_id)
    REFERENCES Supplier(supplier_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE = InnoDB;

-- 5. INVENTORY TABLE
CREATE TABLE Inventory (
    inventory_id INT PRIMARY KEY,
    SKU VARCHAR(20) NOT NULL,
    warehouse_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    reorder_level INT NOT NULL DEFAULT 10,

    CONSTRAINT chk_quantity
    CHECK (quantity >= 0),

    CONSTRAINT chk_reorder
    CHECK (reorder_level >= 0),

    CONSTRAINT unique_product_warehouse
    UNIQUE (SKU, warehouse_id),

    CONSTRAINT fk_inventory_product
    FOREIGN KEY (SKU)
    REFERENCES Product(SKU)
    ON DELETE RESTRICT
    ON UPDATE CASCADE,

    CONSTRAINT fk_inventory_warehouse
    FOREIGN KEY (warehouse_id)
    REFERENCES Warehouse(warehouse_id)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
) ENGINE = InnoDB;

-- Display all tables
SHOW TABLES;
