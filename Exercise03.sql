CREATE DATABASE IF NOT EXISTS ClinicDB;
USE ClinicDB;

CREATE TABLE IF NOT EXISTS Medicines (
    medicine_id INT PRIMARY KEY,
    medicine_name VARCHAR(100),
    price DECIMAL(10,2),
    stock INT
);

CREATE TABLE IF NOT EXISTS Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    change_type VARCHAR(20),
    difference DECIMAL(10,2),
    change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);

INSERT INTO Medicines (medicine_id, medicine_name, price, stock) VALUES
(201, 'Paracetamol', 5000, 100),
(202, 'Amoxicillin', 12000, 50),
(203, 'Vitamin C', 8000, 200);

DROP TRIGGER IF EXISTS TrackPriceChanges;

DELIMITER //
CREATE TRIGGER TrackPriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ!';
    END IF;

    IF NEW.price <> OLD.price THEN
        IF NEW.price > OLD.price THEN
            INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, difference)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price);
        ELSE
            INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, difference)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', OLD.price - NEW.price);
        END IF;
    END IF;
END;
//
DELIMITER ;
