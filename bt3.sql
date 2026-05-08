/*
Phân tích & Giải pháp
1. Đề xuất cấu trúc bảng Price_Changes_Log
Bảng này dùng để lưu lịch sử thay đổi giá thuốc mỗi khi giá trong bảng Medicines bị cập nhật
CREATE TABLE Price_Changes_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT NOT NULL,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    status_change VARCHAR(20) NOT NULL,
    price_difference DECIMAL(10,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
2. Giải pháp Trigger
Trigger cần dùng
Dùng:
BEFORE UPDATE
trên bảng Medicines.
3. Luồng xử lý logic
Trường hợp 1: Giá mới <= 0
Kiểm tra:
NEW.price <= 0
Nếu đúng:
Chặn giao dịch bằng SIGNAL
Báo lỗi:
'Lỗi: Giá thuốc mới không hợp lệ'
Trường hợp 2: Giá tăng
Điều kiện:
NEW.price > OLD.price
Thực hiện:
Ghi log
Trạng thái: 'TĂNG GIÁ'
Chênh lệch:
NEW.price - OLD.price
Trường hợp 3: Giá giảm
Điều kiện:
NEW.price < OLD.price
Thực hiện:
Ghi log
Trạng thái: 'GIẢM GIÁ'
Chênh lệch:
OLD.price - NEW.price
Trường hợp 4: Giá không đổi
Điều kiện:
NEW.price = OLD.price
→ Không làm gì
→ Không sinh log rác.
*/
-- Triển khai SQL
-- Tạo Database
CREATE DATABASE ClinicDB;
USE ClinicDB;
-- Tạo bảng Medicines
CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0
);
-- Tạo bảng Log
CREATE TABLE Price_Changes_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT NOT NULL,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    status_change VARCHAR(20) NOT NULL,
    price_difference DECIMAL(10,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
-- Thêm dữ liệu mẫu
INSERT INTO Medicines(medicine_name, price, stock)
VALUES
('Paracetamol', 10000, 50),
('Amoxicillin', 20000, 30);
-- Tạo Trigger
DELIMITER //

CREATE TRIGGER trg_price_change_log
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    -- Chặn giá không hợp lệ
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
    END IF;

    -- Giá tăng
    IF NEW.price > OLD.price THEN

        INSERT INTO Price_Changes_Log(
            medicine_id,
            old_price,
            new_price,
            status_change,
            price_difference
        )
        VALUES(
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'TĂNG GIÁ',
            NEW.price - OLD.price
        );

    END IF;

    -- Giá giảm
    IF NEW.price < OLD.price THEN

        INSERT INTO Price_Changes_Log(
            medicine_id,
            old_price,
            new_price,
            status_change,
            price_difference
        )
        VALUES(
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'GIẢM GIÁ',
            OLD.price - NEW.price
        );

    END IF;

END //

DELIMITER ;

-- Tăng giá hợp lệ
UPDATE Medicines
SET price = 15000
WHERE medicine_id = 1;

-- Giảm giá hợp lệ
UPDATE Medicines
SET price = 12000
WHERE medicine_id = 1;

-- Cập nhật tồn kho (không đổi giá)
UPDATE Medicines
SET stock = 100
WHERE medicine_id = 1;

-- Nhập giá âm
UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;


SELECT * FROM Price_Changes_Log;