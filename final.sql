-- Tạo bảng Customer
CREATE TABLE Customer (
    customer_id VARCHAR(5) PRIMARY KEY,
    customer_full_name VARCHAR(100) NOT NULL,
    customer_email VARCHAR(100) UNIQUE NOT NULL,
    customer_phone VARCHAR(15) NOT NULL,
    customer_address VARCHAR(255) NOT NULL
);

-- Tạo bảng Room
CREATE TABLE Room (
    room_id VARCHAR(5) PRIMARY KEY,
    room_type VARCHAR(50) NOT NULL,
    room_price DECIMAL(10, 2) NOT NULL,
    room_status VARCHAR(20) NOT NULL, -- Ví dụ: Available, Booked
    room_area INT NOT NULL
);

-- Tạo bảng Booking
CREATE TABLE Booking (
    booking_id SERIAL PRIMARY KEY,
    customer_id VARCHAR(5) REFERENCES Customer(customer_id),
    room_id VARCHAR(5) REFERENCES Room(room_id),
    check_in_date DATE NOT NULL,
    check_out_date DATE NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL
);

-- Tạo bảng Payment
CREATE TABLE Payment (
    payment_id SERIAL PRIMARY KEY,
    booking_id INT REFERENCES Booking(booking_id),
    payment_method VARCHAR(50) NOT NULL,
    payment_date DATE NOT NULL,
    payment_amount DECIMAL(10, 2) NOT NULL
);

-- Chèn dữ liệu bảng Customer
INSERT INTO Customer (customer_id, customer_full_name, customer_email, customer_phone, customer_address) VALUES
('C001', 'Nguyen Anh Tu', 'tu.nguyen@example.com', '0912345678', 'Hanoi, Vietnam'),
('C002', 'Tran Thi Mai', 'mai.tran@example.com', '0923456789', 'Ho Chi Minh, Vietnam'),
('C003', 'Le Minh Hoang', 'hoang.le@example.com', '0934567890', 'Danang, Vietnam'),
('C004', 'Pham Hoang Nam', 'nam.pham@example.com', '0945678901', 'Hue, Vietnam'),
('C005', 'Vu Minh Thu', 'thu.vu@example.com', '0956789012', 'Hai Phong, Vietnam');

-- Chèn dữ liệu bảng Room
INSERT INTO Room (room_id, room_type, room_price, room_status, room_area) VALUES
('R001', 'Single', 100.0, 'Available', 25),
('R002', 'Double', 150.0, 'Booked', 40),
('R003', 'Suite', 250.0, 'Available', 60),
('R004', 'Single', 120.0, 'Booked', 30),
('R005', 'Double', 160.0, 'Available', 35);

-- Chèn dữ liệu bảng Booking
INSERT INTO Booking (customer_id, room_id, check_in_date, check_out_date, total_amount) VALUES
('C001', 'R001', '2025-03-01', '2025-03-05', 400.0),
('C002', 'R002', '2025-03-02', '2025-03-06', 600.0),
('C003', 'R003', '2025-03-03', '2025-03-07', 1000.0),
('C004', 'R004', '2025-03-04', '2025-03-08', 480.0),
('C005', 'R005', '2025-03-05', '2025-03-09', 800.0);

-- Chèn dữ liệu bảng Payment
INSERT INTO Payment (booking_id, payment_method, payment_date, payment_amount) VALUES
(1, 'Cash', '2025-03-05', 400.0),
(2, 'Credit Card', '2025-03-06', 600.0),
(3, 'Bank Transfer', '2025-03-07', 1000.0),
(4, 'Cash', '2025-03-08', 480.0),
(5, 'Credit Card', '2025-03-09', 800.0);

UPDATE Booking 
SET total_amount = total_amount * 0.9 
WHERE check_in_date < '2025-03-03';

DELETE FROM Payment 
WHERE payment_method = 'Cash' AND payment_amount < 500;
DELETE FROM Payment 
WHERE payment_method = 'Cash' AND payment_amount < 500;

SELECT customer_id, customer_full_name, customer_email, customer_phone 
FROM Customer 
ORDER BY customer_full_name DESC;
SELECT room_id, room_type, room_price, room_area 
FROM Room 
ORDER BY room_area ASC;

SELECT c.customer_full_name, b.room_id, b.check_in_date, b.check_out_date 
FROM Customer c 
JOIN Booking b ON c.customer_id = b.customer_id;

SELECT c.customer_id, c.customer_full_name, p.payment_method, p.payment_amount 
FROM Customer c 
JOIN Booking b ON c.customer_id = b.customer_id 
JOIN Payment p ON b.booking_id = p.booking_id 
ORDER BY p.payment_amount ASC;

SELECT * FROM Customer 
ORDER BY customer_full_name DESC 
OFFSET 1 LIMIT 3;

SELECT c.customer_id, c.customer_full_name, COUNT(b.room_id) AS room_count 
FROM Customer c 
JOIN Booking b ON c.customer_id = b.customer_id 
GROUP BY c.customer_id, c.customer_full_name 
HAVING COUNT(b.room_id) >= 2;

SELECT r.room_id, r.room_type, r.room_price, COUNT(b.booking_id) AS booking_count 
FROM Room r 
JOIN Booking b ON r.room_id = b.room_id 
GROUP BY r.room_id, r.room_type, r.room_price 
HAVING COUNT(b.booking_id) >= 3;

SELECT c.customer_id, c.customer_full_name, b.room_id, SUM(p.payment_amount) AS total_paid 
FROM Customer c 
JOIN Booking b ON c.customer_id = b.customer_id 
JOIN Payment p ON b.booking_id = p.booking_id 
GROUP BY c.customer_id, c.customer_full_name, b.room_id 
HAVING SUM(p.payment_amount) > 1000;

SELECT customer_id, customer_full_name, customer_email, customer_phone 
FROM Customer 
WHERE customer_full_name LIKE '%Minh%' OR customer_address LIKE '%Hanoi%' 
ORDER BY customer_full_name ASC;

SELECT room_id, room_type, room_price 
FROM Room 
ORDER BY room_price DESC 
LIMIT 5 OFFSET 5;

CREATE VIEW view_early_bookings AS 
SELECT b.room_id, r.room_type, b.customer_id, c.customer_full_name 
FROM Booking b 
JOIN Room r ON b.room_id = r.room_id 
JOIN Customer c ON b.customer_id = c.customer_id 
WHERE b.check_in_date < '2025-03-04';

CREATE VIEW view_large_rooms AS 
SELECT c.customer_id, c.customer_full_name, b.room_id, r.room_area, b.check_in_date 
FROM Customer c 
JOIN Booking b ON c.customer_id = b.customer_id 
JOIN Room r ON b.room_id = r.room_id 
WHERE r.room_area > 30;

CREATE OR REPLACE FUNCTION func_check_insert_booking() 
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.check_in_date > NEW.check_out_date THEN
        RAISE EXCEPTION 'Ngày đặt phòng không thể sau ngày trả phòng được!';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER check_insert_booking
BEFORE INSERT ON Booking
FOR EACH ROW
EXECUTE FUNCTION func_check_insert_booking();

CREATE OR REPLACE FUNCTION func_update_room_status() 
RETURNS TRIGGER AS $$
BEGIN
    UPDATE Room 
    SET room_status = 'Booked' 
    WHERE room_id = NEW.room_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_room_status_on_booking
AFTER INSERT ON Booking
FOR EACH ROW
EXECUTE FUNCTION func_update_room_status();

CREATE OR REPLACE PROCEDURE add_customer(
    p_id VARCHAR(5),
    p_name VARCHAR(100),
    p_email VARCHAR(100),
    p_phone VARCHAR(15),
    p_address VARCHAR(255)
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Customer (customer_id, customer_full_name, customer_email, customer_phone, customer_address)
    VALUES (p_id, p_name, p_email, p_phone, p_address);
END;
$$;

CREATE OR REPLACE PROCEDURE add_payment(
    p_booking_id INT,
    p_payment_method VARCHAR(50),
    p_payment_amount DECIMAL(10, 2),
    p_payment_date DATE
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO Payment (booking_id, payment_method, payment_amount, payment_date)
    VALUES (p_booking_id, p_payment_method, p_payment_amount, p_payment_date);
END;
$$;