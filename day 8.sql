-- Day 8 - set 2 AIRLINE SEAT BOOKING

CREATE DATABASE airline_db;
USE airline_db;

CREATE TABLE flights (flight_id INT PRIMARY KEY,
 flight_name VARCHAR(100));

CREATE TABLE passengers (passenger_id INT PRIMARY KEY, 
passenger_name VARCHAR(100));

CREATE TABLE seats (seat_id INT PRIMARY KEY, 
flight_id INT, seat_number VARCHAR(10), seat_status VARCHAR(20),
 FOREIGN KEY (flight_id) REFERENCES flights(flight_id));

CREATE TABLE bookings (booking_id INT PRIMARY KEY AUTO_INCREMENT,
 passenger_id INT, seat_id INT, fare DECIMAL(10,2), booking_date DATE, FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id), FOREIGN KEY (seat_id) REFERENCES seats(seat_id));

INSERT INTO flights VALUES (1,'Air India 101'),(2,'IndiGo 202');

INSERT INTO passengers VALUES (1,'Arun'),(2,'Priya'),(3,'Ravi'),
(4,'Divya'),(5,'Kiran');

INSERT INTO seats VALUES (101,1,'A1','Available'),(102,1,'A2','Available'),
(103,1,'A3','Available'),(104,2,'B1','Available'),(105,2,'B2','Available');

INSERT INTO bookings (passenger_id,seat_id,fare,booking_date) VALUES (1,101,5000,'2026-12-20'),
(2,102,6000,'2026-12-20'),(3,103,5000,'2026-12-20'),(4,104,7000,'2026-12-20'),(5,105,7000,'2026-12-20');

-- 1. Booking transactions using SELECT
START TRANSACTION;

SELECT seat_status FROM seats WHERE seat_id = 101 FOR UPDATE;

UPDATE seats SET seat_status = 'Booked' WHERE seat_id = 101 AND seat_status = 'Available';

INSERT INTO bookings (passenger_id, seat_id, fare, booking_date) VALUES (1,101,5000,CURDATE());

COMMIT;

-- 2. simulations
START TRANSACTION;
SELECT seat_status FROM seats WHERE seat_id = 102 FOR UPDATE;
UPDATE seats SET seat_status = 'Booked' WHERE seat_id = 102;

START TRANSACTION;
SELECT seat_status FROM seats WHERE seat_id = 102 FOR UPDATE;

COMMIT;
ROLLBACK;

-- 3. Ranked reports
SELECT f.flight_name,p.passenger_name,b.fare,RANK() OVER (PARTITION BY f.flight_id ORDER BY b.fare DESC)
 AS fare_rank,DENSE_RANK()
 OVER (PARTITION BY f.flight_id ORDER BY b.fare DESC)
 AS dense_position FROM bookings b JOIN passengers p ON b.passenger_id=p.passenger_id 
 JOIN seats s ON b.seat_id=s.seat_id 
 JOIN flights f ON s.flight_id=f.flight_id;
 
 -- 5. Correlated subqueries for passengers whose fare is above the avg fare
 SELECT p.passenger_name,b.fare FROM bookings b 
 JOIN passengers p ON b.passenger_id=p.passenger_id 
 JOIN seats s ON b.seat_id=s.seat_id WHERE b.fare > 
 (SELECT AVG(b2.fare) FROM bookings b2 
 JOIN seats s2 ON b2.seat_id=s2.seat_id
 WHERE s2.flight_id=s.flight_id);
 
 -- Locking notes for session 1 and 2
-- Session 1 locks the seat row.
-- Session 2 waits for the lock.
-- After Session 1 commits, Session 2 gets access.
-- Only one customer should successfully book the seat.