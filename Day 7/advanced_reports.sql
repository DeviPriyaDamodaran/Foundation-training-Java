-- Day 7 assignment - set 1 logistic shipment analysis

CREATE DATABASE logistics_db;
use logistics_db;
CREATE TABLE hubs (
    hub_id INT PRIMARY KEY,
    hub_name VARCHAR(100),
    city VARCHAR(50)
);
CREATE TABLE carriers (
    carrier_id INT PRIMARY KEY,
    carrier_name VARCHAR(100)
);
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100),
    city VARCHAR(50)
);
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    supervisor_id INT,
    FOREIGN KEY (supervisor_id)
    REFERENCES employees(employee_id)
);
CREATE TABLE shipments (
    shipment_id INT PRIMARY KEY,
    customer_id INT,
    carrier_id INT,
    origin_hub INT,
    destination_hub INT,
    shipping_cost DECIMAL(10,2),
    shipment_date DATE,
    expected_delivery DATE,
    actual_delivery DATE,

    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id),

    FOREIGN KEY (carrier_id)
    REFERENCES carriers(carrier_id),

    FOREIGN KEY (origin_hub)
    REFERENCES hubs(hub_id),

    FOREIGN KEY (destination_hub)
    REFERENCES hubs(hub_id)
);
CREATE TABLE delivery_events (
    event_id INT PRIMARY KEY,
    shipment_id INT,
    event_status VARCHAR(50),
    event_date DATE,
    hub_id INT,

    FOREIGN KEY (shipment_id)
    REFERENCES shipments(shipment_id),

    FOREIGN KEY (hub_id)
    REFERENCES hubs(hub_id)
);
INSERT INTO hubs VALUES
(1, 'Central Hub', 'Chennai'),(2, 'North Hub', 'Delhi'),
(3, 'South Hub', 'Bangalore'),(4, 'West Hub', 'Mumbai'),
(5, 'East Hub', 'Kolkata');
INSERT INTO carriers VALUES
(101, 'BlueDart'),
(102, 'DTDC'),
(103, 'Delhivery'),
(104, 'FedEx');
INSERT INTO customers VALUES
(1, 'Arun', 'Chennai'),(2, 'Priya', 'Bangalore'),
(3, 'Ravi', 'Delhi'),(4, 'Divya', 'Mumbai'),
(5, 'Kiran', 'Chennai');

INSERT INTO employees VALUES
(1, 'Rahul', NULL),(2, 'Suresh', 1),
(3, 'Meena', 1),(4, 'Karthik', 2),
(5, 'Anu', 2);
INSERT INTO shipments VALUES
(201, 1, 101, 1, 2, 500, '2026-01-01', '2026-01-03', '2026-01-07'),
(202, 1, 102, 1, 3, 700, '2026-01-05', '2026-01-08', '2026-01-08'),
(203, 1, 103, 2, 4, 900, '2026-01-10', '2026-01-12', '2026-01-16'),
(204, 1, 104, 3, 5, 600, '2026-01-15', '2026-01-18', '2026-01-19'),
(205, 2, 101, 2, 1, 800, '2026-02-01', '2026-02-04', '2026-02-09'),
(206, 2, 102, 3, 2, 400, '2026-02-05', '2026-02-08', '2026-02-08'),
(207, 3, 103, 4, 3, 1000, '2026-02-10', '2026-02-13', '2026-02-18'),
(208, 3, 104, 5, 4, 750, '2026-02-15', '2026-02-18', '2026-02-18'),
(209, 4, 101, 1, 4, 1200, '2026-03-01', '2026-03-04', '2026-03-10'),
(210, 5, 102, 2, 3, 550, '2026-03-05', '2026-03-08', '2026-03-08');
INSERT INTO delivery_events VALUES
(1, 201, 'Dispatched', '2026-01-01', 1),
(2, 201, 'Delivered', '2026-01-07', 2),
(3, 202, 'Dispatched', '2026-01-05', 1),
(4, 202, 'Delivered', '2026-01-08', 3),
(5, 203, 'Dispatched', '2026-01-10', 2),
(6, 203, 'Delivered', '2026-01-16', 4),
(7, 204, 'Dispatched', '2026-01-15', 3),
(8, 204, 'Delivered', '2026-01-19', 5);

-- 1. 10 SQL BUSINESS QUESTIONS

-- shipment delayed for three or more days
SELECT
    s.shipment_id,
    c.carrier_name,
    s.expected_delivery,
    s.actual_delivery,
    DATEDIFF(s.actual_delivery, s.expected_delivery)
    AS delay_days
FROM shipments s
INNER JOIN carriers c
ON s.carrier_id = c.carrier_id
WHERE DATEDIFF(s.actual_delivery, s.expected_delivery) > 2;

-- hubs with no shipments
SELECT
    h.hub_id,
    h.hub_name
FROM hubs h
LEFT JOIN shipments s
ON h.hub_id = s.origin_hub
WHERE s.shipment_id IS NULL;

-- displaying all hubs and shipment count
SELECT
    h.hub_id,
    h.hub_name,
    COUNT(s.shipment_id) AS total_inbound_shipments
FROM shipments s
RIGHT JOIN hubs h
ON s.destination_hub = h.hub_id
GROUP BY h.hub_id, h.hub_name;

-- displaying employees and supervisors
SELECT
    e.employee_id,
    e.employee_name,
    s.employee_name AS supervisor_name
FROM employees e
LEFT JOIN employees s
ON e.supervisor_id = s.employee_id;

-- shipment details wit delivery
SELECT
    s.shipment_id,
    c.carrier_name,
    d.event_status,
    d.event_date,
    h.hub_name
FROM shipments s
INNER JOIN carriers c
ON s.carrier_id = c.carrier_id
INNER JOIN delivery_events d
ON s.shipment_id = d.shipment_id
INNER JOIN hubs h
ON d.hub_id = h.hub_id;

-- customers and total shipment count
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(s.shipment_id) AS total_shipments
FROM customers c
LEFT JOIN shipments s
ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.customer_name;

-- shipments with sent and destination hubs
SELECT
    s.shipment_id,
    origin.hub_name AS origin_hub,
    destination.hub_name AS destination_hub,
    s.shipping_cost
FROM shipments s
INNER JOIN hubs origin
ON s.origin_hub = origin.hub_id
INNER JOIN hubs destination
ON s.destination_hub = destination.hub_id;

-- customers who has shipped from every port
SELECT
    c.customer_id,
    c.customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM hubs h
    WHERE NOT EXISTS (
        SELECT 1
        FROM shipments s
        WHERE s.customer_id = c.customer_id
        AND s.destination_hub = h.hub_id
    )
);

-- 3. two subqueries as joins

-- customer who shipped from every hub
SELECT
    c.customer_id,
    c.customer_name
FROM customers c
INNER JOIN shipments s
ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT s.destination_hub) =
(SELECT COUNT(*) FROM hubs);

-- finding cutomers who have placed order
SELECT DISTINCT c.customer_name
FROM customers c
INNER JOIN shipments s
ON c.customer_id = s.customer_id;

-- 4. nested subquery - 2nd higest shipping cost per hub
SELECT
    h.hub_id,
    h.hub_name,
    (
        SELECT MAX(s1.shipping_cost)
        FROM shipments s1
        WHERE s1.origin_hub = h.hub_id
        AND s1.shipping_cost < (
            SELECT MAX(s2.shipping_cost)
            FROM shipments s2
            WHERE s2.origin_hub = h.hub_id
        )
    ) AS second_highest_cost
FROM hubs h;

-- 5. joins and reason for choosing
-- Inner joins - used only hwen matchng records between tables were required
-- self join - used when data with relationships from same tables are used
-- left join - used when all records from left table needs to be displayed
-- right join - used when the records only from right table needs to be displayed