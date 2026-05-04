DROP DATABASE IF EXISTS `Hackathon`;
CREATE DATABASE `Hackathon`;

USE `Hackathon`;

CREATE TABLE `Movies`(
	`movie_id`  VARCHAR(5) PRIMARY KEY, 
    `title` VARCHAR(150) NOT NULL UNIQUE,
    `genre` VARCHAR(50) NOT NULL,
    `duration` INT NOT NULL, 
    `ticket_price` DECIMAL(10, 2) NOT NULL,
    `status` VARCHAR(20) NOT NULL CHECK (`status` IN ('Showing', 'Coming Soon', 'Ended'))
);

CREATE TABLE `Customers` (
	`customer_id` VARCHAR(5) PRIMARY KEY,
    `full_name`	VARCHAR(100) NOT NULL,
    `email` VARCHAR(100) NOT NULL UNIQUE,
    `phone` VARCHAR(15) NOT NULL,
    `customer_type` VARCHAR(50) NOT NULL CHECK(`customer_type` IN ('Standard', 'VIP', 'Student'))
);

CREATE TABLE `Bookings`(
	`booking_id` INT PRIMARY KEY AUTO_INCREMENT,
    `movie_id` VARCHAR(5) NOT NULL,
    `customer_id` VARCHAR(5) NOT NULL,
    `booking_date` DATE NOT NULL,
    `seat_number` VARCHAR(10),
    CONSTRAINT `fk_Movie_Booking`
    FOREIGN KEY (`movie_id`) REFERENCES `Movies`(`movie_id`),
    CONSTRAINT `fk_Customer_Booking`
    FOREIGN KEY (`customer_id`) REFERENCES `Customers`(`customer_id`)
);

CREATE TABLE `Payments`(
	`payment_id` INT PRIMARY KEY AUTO_INCREMENT,
    `booking_id` INT NOT NULL, 
    `amount` DECIMAL(10, 2) NOT NULL,
    `payment_method` VARCHAR(50) NOT NULL
);
-- THÊM RẰNG BUỘC 
-- Thêm ràng buộc cho cột duration: thời lượng phải lớn hơn 0.
ALTER TABLE `movies`
ADD CONSTRAINT `Check_Duration` CHECK(`duration` >0);
-- Thiết lập giá trị mặc định cho cột status là 'Coming Soon'.
ALTER TABLE `movies`
MODIFY `status` VARCHAR(20) CHECK(`status` IN ('Showing', 'Coming Soon', 'Ended', 'Coming Soon'));

-- Thêm cột release_year (INT) vào bảng Movies.
ALTER TABLE `movies`
ADD COLUMN `release_year` INT NOT NULL
AFTER `status`;

-- Chèn dữ liệu và Thao tác

INSERT INTO `movies`
VALUES
	('V01', 'Lật Mặt 7', 'Gia đình', 138, 100000.00, 'Showing', 2024),
    ('V02', 'Dune 2', 'Hành động', 166, 120000.00, 'Ended', 2024),
    ('V03', 'Conan 27', 'Hoạt hình', 110, 90000.00, 'Showing', 2024),
    ('V04', 'Mai', 'Tâm lý', 131, 100000.00, 'Ended', 2024),
    ('V05', 'Joker 2', 'Tâm lý', 138, 150000.00, 'Showing', 2024);
    
INSERT INTO `customers`
VALUES
	('C01', 'Phạm Minh Tuấn', 'tuan.pm@gmail.com', '0912223344', 'VIP'),
    ('C02', 'Nguyễn Thu Thủy', 'thuy.nt@gmail.com', '0987778899', 'Standard'),
    ('C03', 'Trần Trung Kiên', 'kien.tt@gmail.com', '0944556677', 'Student'),
	('C04', 'Hoàng Bảo Yến', 'yen.hb@gmail.com', '0966112233', 'Standard'),
	('C05', 'Ngô Quang Huy', 'huy.nq@gmail.com', '0977889900', 'VIP');
    
INSERT INTO `bookings`
VALUES
	(1, 'V01', 'C01', '2025-11-10', 'A12'),
	(2, 'V03', 'C03', '2025-11-12', 'B05'),
	(3, 'V05', 'C05', '2025-11-15', 'F01'),
	(4, 'V01', 'C02', '2025-12-01', 'A13'),
	(5, 'V03', 'C01', '2025-12-05', 'C10'),
	(6, 'V05', 'C04', '2025-12-10', 'G08');
    
INSERT INTO `payments`
VALUES
	(1, 1, 100000.00, 'Ví điện tử'),
	(2, 2, 90000.00, 'Tiền mặt'),
	(3, 3, 150000.00, 'Thẻ');
    
-- CẬP NHẬP VÀ XÓA
-- Cập nhật customer_type của khách hàng 'C02' thành 'VIP'.
-- ĐẶT AN TOÀN CẬP NHẬP ĐI TRƯỚC
SET SQL_SAFE_UPDATES = 0;

UPDATE `customers`
SET `customer_type` = 'VIP'
WHERE `customer_id` = 'C02';

-- Giảm giá vé (ticket_price) đi 5% cho các phim thuộc thể loại 'Tâm lý'.
UPDATE `movies`
SET `ticket_price` = `ticket_price` * 0.95
WHERE `genre` = 'Tâm lý';
-- Xóa các thanh toán (Payments) có số tiền nhỏ hơn 100,000.
DELETE FROM `payments`
WHERE `amount` < 100000.00;
-- Cập nhật status của các phim sản xuất trước năm 2024 thành 'Ended'.

UPDATE `movies`
SET `status` = 'Ended'
WHERE `release_year` < 2024;

-- Cập nhật seat_number thành 'S00' cho khách 'C01' mượn trong tháng 11/2025 mà chưa có số ghế. 
UPDATE `bookings`
SET `seat_number` = 'S00'
WHERE `customer_id` = 'C01' AND (`booking_date` >= '2025-11-01' AND `booking_date` <= '2025-11-30');

-- Truy vấn dữ liệu
-- Liệt kê phim có giá vé từ 80,000 đến 120,000.
SELECT *
FROM `movies`
WHERE `ticket_price` BETWEEN 80000.00 AND 120000.00;
-- Lấy full_name, email của khách hàng họ 'Nguyễn'
SELECT `full_name`, `email`
FROM `customers`
WHERE `full_name` LIKE 'Nguyễn %';

-- Hiển thị title, genre, sắp xếp theo duration giảm dần.
SELECT `title`, `genre`, `duration`
FROM `movies`
ORDER BY `duration` DESC;
-- Lấy ra 3 bộ phim mới nhất (theo release_year).
SELECT *
FROM `movies`
ORDER BY `release_year` DESC
LIMIT 3;

-- Hiển thị đơn đặt vé diễn ra trong tháng 11/2025.
SELECT *
FROM `bookings`
WHERE `booking_date` BETWEEN '2025-11-01' AND '2025-11-30';

-- Tìm phim có tên bắt đầu bằng 'L' hoặc kết thúc bằng 'i'.
SELECT `movie_id`, `title`, `genre`, `duration`
FROM `movies`
WHERE (`title` LIKE 'L%') OR (`title` LIKE '%i');
-- Lấy đơn đặt vé từ ngày '2025-11-01' đến '2025-12-15
SELECT *
FROM `bookings`
WHERE `booking_date` BETWEEN '2025-11-01' AND '2025-12-15'; 

-- 8. Sắp xếp danh sách khách hàng theo tên (A-Z).

SELECT *
FROM `customers`
ORDER BY `full_name` ASC;

-- TRUY VẤN Nâng cao 
-- 1. Hiển thị thông tin đặt vé của khách hàng loại 'VIP'.
SELECT M. `movie_id`,M.`title`, C. `customer_id`, C.`full_name`, B.`seat_number`, B. `booking_date`
FROM `bookings` B
INNER JOIN `customers` C ON C. `customer_id` = B. `customer_id`
INNER JOIN `movies` M ON M .`movie_id` = B. `movie_id`
WHERE C. `customer_type` = 'VIP';

-- 2. Thống kê mỗi thể loại có bao nhiêu bộ phim.
SELECT `genre`, COUNT(`genre`) AS `Số Bộ Phim`
FROM `movies`
GROUP BY `genre`;

-- 3. Liệt kê khách hàng và tổng số lần đặt vé (hiển thị cả người chưa đặt).
SELECT C. `customer_id`, C. `full_name`, COUNT(B.`customer_id`) AS `Số lần đặt`
FROM `bookings` B 
RIGHT JOIN `customers` C ON C. `customer_id` =  B. `customer_id`
GROUP BY C. `customer_id`, C. `full_name`;

-- 4. Tìm các bộ phim chưa từng được đặt vé.
SELECT `movie_id`, `title`, `genre`, `duration`, `ticket_price`
FROM `movies`
WHERE `movie_id` NOT IN (SELECT DISTINCT `movie_id` FROM `bookings`);
-- 5.  Tính tổng số tiền mỗi khách đã thanh toán.
SELECT C.`customer_id`, C. `full_name`, C. `email`, C. `phone`, SUM(`amount`) AS `Tổng số tiền`
FROM `payments`P
INNER JOIN `bookings` B ON B. `booking_id` = P. `booking_id`
INNER JOIN `customers` C ON C. `customer_id` = B. `customer_id`
GROUP BY C.`customer_id`, C. `full_name`, C. `email`, C. `phone`;

-- 6. Hiển thị tên khách đã đặt trên 2 bộ phim khác nhau.
SELECT DISTINCT C. `customer_id`, C. `full_name`, GROUP_CONCAT(M.`title`) AS `Các bộ phim xem`, COUNT(B.`customer_id`) AS `số lần đi xem phim`
FROM `bookings` B
INNER JOIN `customers` C ON C. `customer_id` = B. `customer_id`
INNER JOIN `movies` M ON M. `movie_id` = B. `movie_id`
GROUP BY C. `customer_id`, C. `full_name`
HAVING COUNT(B.`customer_id`) >= 2;

-- 7. Tìm khách đã đặt phim có giá vé cao nhất.
SELECT C. `customer_id`, C. `full_name`, C. `email`, C.`phone`
FROM `bookings` B
INNER JOIN `customers` C ON C. `customer_id` = B. `customer_id`
INNER JOIN `movies` M ON M. `movie_id` = B. `movie_id`
WHERE M. `ticket_price` = (SELECT MAX(`ticket_price`) FROM `movies`);
-- 8. Liệt kê phim 'Hành động' đã được đặt vé ít nhất 1 lần.  
SELECT M.`movie_id`,M.`title`, M.`genre`, COUNT(B.`movie_id`) AS `Số lần đặt vé`
FROM `bookings` B
INNER JOIN `movies` M ON M . `movie_id` = B. `movie_id`
WHERE M.`genre` = 'Hành động'
GROUP BY M.`movie_id`,M.`title`, M.`genre`
HAVING COUNT(B.`movie_id`) >=1;


