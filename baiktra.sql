CREATE DATABASE ticket_management;
USE ticket_management;

-- Customers
CREATE TABLE customers(
	customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(250) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(250) NOT NULL,
    register_date DATE
);

-- Internet Packages
CREATE TABLE internet_packages(
	package_id VARCHAR(10) PRIMARY KEY,
    package_name VARCHAR(100) NOT NULL,
    max_speed INT CHECK(max_speed > 0),
    monthly_fee DECIMAL(10 , 2)
);

-- Subscriptions
CREATE TABLE subscriptions(
	subscription_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10),
    package_id VARCHAR(10),
    start_date DATE,
    end_date DATE,
    status VARCHAR(20) CHECK(status IN ('Active', 'Expired', 'Cancelled')),
    
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (package_id) REFERENCES internet_packages(package_id)
);

-- Support Tickets
CREATE TABLE support_tickets(
	ticket_id VARCHAR(10) PRIMARY KEY,
    subscription_id VARCHAR(10),
    created_date DATE,
    issue_content TEXT,
    status VARCHAR(20) CHECK(status IN ('Pending', 'Resolved', 'Rejected')),
    
    FOREIGN KEY (subscription_id) REFERENCES subscriptions(subscription_id)
);

-- Ticket Processing Log
CREATE TABLE ticket_processing_log(
	log_id VARCHAR(10) PRIMARY KEY,
    ticket_id VARCHAR(10),
    action_detail TEXT,
    recorded_at DATETIME,
    processor VARCHAR(20),
    
    FOREIGN KEY (ticket_id) REFERENCES support_tickets(ticket_id)
);

-- Insert Customers
INSERT INTO customers(customer_id , full_name , phone , email , register_date) VALUES 
('C001' , 'Nguyen Minh Quan' , '0901112233' , 'quan.nm@gmail.com' , '2024-01-10'),
('C002' , 'Tran Bao Chau' , '0988777666' , 'chau.tb@yahoo.com' , '2024-04-15'),
('C003' , 'Le Hoang Kiet' , '0903334455' , 'kiet.lh@gmail.com' , '2025-03-20'),
('C004' , 'Pham Gia Bao' , '0355556677' , 'bao.pg@outlook.com' , '2025-09-01'),
('C005' , 'Hoang Minh Thu' , '0779998811' , 'thu.hm@gmail.com' , '2026-02-01'),
('C006' , 'NmTan' , '03618361836' , 'tan@gmail.com' , '2025-09-19');

-- Insert Packages
INSERT INTO internet_packages(package_id , package_name , max_speed , monthly_fee) VALUES
('PKG01' , 'Fiber Basic' , 100 , 250000),
('PKG02' , 'Fiber Premium' , 300 , 500000),
('PKG03' , 'Fiber Business' , 500 , 1200000),
('PKG04' , 'Gaming Ultra' , 1000 , 2000000),
('PKG05' , 'Home Economy' , 50 , 180000);

-- Insert Subscriptions
INSERT INTO subscriptions(subscription_id , customer_id , package_id , start_date , end_date , status) VALUES 
('SUB101' , 'C001' , 'PKG01' , '2024-01-10' , '2025-01-10' , 'Expired'),
('SUB102' , 'C002' , 'PKG02' , '2024-04-15' , '2026-04-15' , 'Active'),
('SUB103' , 'C003' , 'PKG03' , '2025-03-20' , '2027-03-20' , 'Active'),
('SUB104' , 'C004' , 'PKG05' , '2025-09-01' , '2026-09-01' , 'Active'),
('SUB105' , 'C005' , 'PKG04' , '2026-02-01' , '2027-02-01' , 'Active'),
('SUB106' , 'C006' , 'PKG04' , '2025-12-20' , '2027-12-20' , 'Active');

-- Insert Support Tickets
INSERT INTO support_tickets(ticket_id , subscription_id , created_date , issue_content , status) VALUES
('TIC901' , 'SUB102' , '2024-06-01' , 'Mat ket noi internet' , 'Resolved'),
('TIC902' , 'SUB103' , '2025-05-10' , 'Mang cham vao buoi toi' , 'Pending'),
('TIC903' , 'SUB101' , '2024-11-15' , 'Loi modem wifi' , 'Resolved'),
('TIC904' , 'SUB104' , '2025-12-20' , 'Khong vao duoc mang' , 'Rejected'),
('TIC905' , 'SUB105' , '2026-03-05' , 'Yeu cau nang cap modem' , 'Pending');

-- Insert Ticket Logs
INSERT INTO ticket_processing_log(log_id , ticket_id , action_detail , recorded_at , processor) VALUES
('L001' , 'TIC901' , 'Da kiem tra duong truyen' , '2024-06-01 09:00:00' , 'Staff_01'),
('L002' , 'TIC901' , 'Hoan tat sua loi internet' , '2024-06-01 14:00:00' , 'Staff_01'),
('L003' , 'TIC902' , 'Dang xu ly toc do mang' , '2025-05-11 10:30:00' , 'Staff_02'),
('L004' , 'TIC904' , 'Tu choi ho tro do loi khach hang' , '2025-12-21 15:00:00' , 'Staff_03'),
('L005' , 'TIC905' , 'Da tiep nhan yeu cau nang cap' , '2026-03-05 16:30:00' , 'Staff_04');

UPDATE internet_packages
SET monthly_fee = monthly_fee * 1.1
WHERE max_speed > 300;

SELECT * FROM internet_packages;

DELETE FROM ticket_processing_log
WHERE recorded_at < '2025-01-01';
SELECT * FROM ticket_processing_log;

-- Phan 2 
-- cau 1 
SELECT * FROM subscriptions 
WHERE status = 'Active' AND YEAR(end_date) = 2027;

-- cau 2
SELECT full_name , email FROM customers
WHERE full_name LIKE '%Hoang%' AND register_date > '2025-01-01';

-- cau 3 
SELECT * FROM internet_packages
ORDER BY monthly_fee DESC
LIMIT 3 OFFSET 1;

-- Phan 3 
-- cau 1 
SELECT c.full_name , ip.package_name , s.start_date , st.issue_content
FROM subscriptions s
LEFT JOIN internet_packages ip ON ip.package_id = s.package_id
LEFT JOIN customers c ON c.customer_id = s.customer_id
LEFT JOIN support_tickets st ON st.subscription_id = s.subscription_id;

-- cau 2
SELECT customers.full_name , COUNT(ticket_id) resolved_request
FROM customers
JOIN subscriptions ON customers.customer_id = subscriptions.customer_id
JOIN support_tickets ON subscriptions.subscription_id = support_tickets.subscription_id
WHERE support_tickets.status = 'Resolved'
GROUP BY customers.full_name
HAVING resolved_request >= 1;

-- cau 3 
SELECT ip.package_id,ip.package_name,COUNT(s.subscription_id) total_customers
FROM internet_packages ip
JOIN subscriptions s ON ip.package_id = s.package_id
GROUP BY ip.package_id, ip.package_name
HAVING COUNT(s.subscription_id) = (
	SELECT MAX(total_subscribers)
    FROM (
		SELECT COUNT(subscription_id) total_subscribers
        FROM subscriptions
        GROUP BY package_id
    ) AS sub_total
);

-- Phan 4
-- cau 1 
CREATE INDEX idx_subscription_status ON subscriptions(status , start_date);

-- cau 2
CREATE VIEW vw_customer_package_summary AS 
SELECT customers.full_name , COUNT(internet_packages.package_id) total_packages , SUM(internet_packages.monthly_fee) total_fee
FROM customers
JOIN subscriptions ON subscriptions.customer_id = customers.customer_id
JOIN internet_packages ON internet_packages.package_id = subscriptions.package_id
GROUP BY customers.full_name;

SELECT * FROM vw_customer_package_summary;


-- phan 5 
-- cau 2
DELIMITER //

CREATE TRIGGER trg_subscription_delete
BEFORE DELETE 
ON subscriptions
FOR EACH ROW
BEGIN
    IF OLD.status = 'Active' THEN 
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong the xoa !';
	END IF ;
END //
DELIMITER ;

DELETE FROM subscriptions
WHERE subscription_id = 'SUB102';

-- phan 6 
-- cau 1
DELIMITER //

CREATE PROCEDURE sp_check_package_speed(
	IN p_package_id VARCHAR(10),
    OUT message VARCHAR(50)
)

BEGIN
	DECLARE v_speed_int INT;
    
    SELECT max_speed INTO v_speed_int
    FROM internet_packages
    WHERE p_package_id = package_id;
    
    IF v_speed_int >= 500 THEN
		SET message = 'High Speed';
	ELSE 
		SET message = 'Normal Speed';
	END IF;
END //
DELIMITER ;

CALL sp_check_package_speed('PKG01' , @message);
SELECT @message;