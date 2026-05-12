DROP DATABASE IF EXISTS ArmyManagement;
CREATE DATABASE ArmyManagement;
USE ArmyManagement;

CREATE TABLE UNITS (
	unit_id INT PRIMARY KEY,
    unit_name VARCHAR(100) NOT NULL,
    location VARCHAR(100) NOT NULL,
    commander_name VARCHAR(100) NOT NULL
);

CREATE TABLE SOLDIERS (
	soldier_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    rank_level ENUM ('Binh nhất','Thượng úy','Trung úy','Thiếu tá'),
    phone_number INT UNIQUE,
    unit_id INT,
    FOREIGN KEY (unit_id) REFERENCES UNITS (unit_id),
    birth_date DATETIME
);

CREATE TABLE MISSIONS (
	mission_id INT PRIMARY KEY,
    mission_name VARCHAR(100) NOT NULL,
    start_date DATETIME,
    budget DECIMAL(15,2) CHECK (budget > 0),
    status ENUM ('Planned', 'Ongoing', 'Completed')
);

CREATE TABLE ASSIGNMENTS (
	assignment_id INT PRIMARY KEY,
    soldier_id INT,
    FOREIGN KEY (soldier_id) REFERENCES SOLDIERS (soldier_id),
    mission_id INT,
    FOREIGN KEY (mission_id) REFERENCES MISSIONS (mission_id),
    role VARCHAR(100),
    assigned_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE TRAINING_LOG (
	log_id INT PRIMARY KEY,
    soldier_id INT,
    FOREIGN KEY (soldier_id) REFERENCES SOLDIERS (soldier_id),
    activity_name VARCHAR(255),
    result_score DECIMAL(2,1) CHECK (result_score BETWEEN 0.0 AND 10.0) DEFAULT 5.0,
    log_date DATETIME
);

INSERT INTO UNITS
VALUES
	(1, 'Sư đoàn Bộ binh 1', 'Hà Nội', 'Nguyễn Chí Thanh'),
	(2, 'Lữ đoàn Đặc công 2', 'Nha Trang', 'Phạm Văn Trà'),
	(3, 'Trung đoàn Pháo binh 3', 'Đà Nẵng', 'Trần Can'),
	(4, 'Sư đoàn Không quân 4', 'Biên Hòa', 'Lê Trọng Tấn'),
	(5, 'Bộ tư lệnh Vùng 5 Hải quân', 'Phú Quốc', 'Nguyễn Văn Hiến');

INSERT INTO SOLDIERS
VALUES
	(101, 'Nguyễn Văn Quyết', 'Thượng úy', '090111222', 1, '1995-05-15'),
	(102, 'Trần Minh Chiến', 'Trung úy', '090333444', 1, '1998-11-20'),
	(103, 'Lê Hồng Anh', 'Thiếu tá', '091555666', 2, '1985-02-10'),
	(104, 'Phạm Đức Thắng', 'Thượng úy', '098777888', 3, '2001-07-25'),
	(105, 'Hoàng Phi Hổ', 'Binh nhất', '097999000', 5, '2003-12-30');

INSERT INTO MISSIONS
VALUES
	(501, 'Chiến dịch Xanh', '2024-01-01', 600000000, 'Ongoing'),
	(502, 'Cứu hộ bão lũ', '2024-05-10', 200000000, 'Completed'),
	(503, 'Chiến dịch Biên giới', '2024-06-15', 1500000000, 'Planned'),
	(504, 'Diễn tập thực địa', '2024-03-20', 450000000, 'Completed'),
	(505, 'Tuần tra biển đảo', '2024-02-15', 800000000, 'Ongoing');

INSERT INTO ASSIGNMENTS
VALUES
	(1, 101, 501, 'Chỉ huy mũi nhọn', '2024-01-01'),
	(2, 102, 501, 'Trinh sát', '2024-01-01'),
	(3, 103, 502, 'Đội trưởng cứu hộ', '2024-05-10'),
	(4, 104, 504, 'Pháo thủ', '2024-03-20'),
	(5, 105, 505, 'Tuần tra viên', '2024-02-15');

INSERT INTO TRAINING_LOG
VALUES
	(1, 101, 'Bắn súng AK47', 9.5, '2024-01-10'),
	(2, 102, 'Chạy vũ trang 10km', 4.5, '2023-12-15'),
	(3, 103, 'Chiến thuật đặc công', 8.0, '2024-02-20'),
	(4, 104, 'Kỹ thuật pháo binh', 2.5, '2023-11-05'),
	(5, 105, 'Bơi sinh tồn', 7.0, '2024-03-01');

UPDATE MISSIONS
SET budget = budget * 1.5
WHERE status = 'Ongoing';

DELETE FROM TRAINING_LOG
WHERE result_score < 3.0;

SELECT full_name, rank_level, unit_id FROM SOLDIERS
WHERE rank_level = 'Thượng úy' OR unit_id = 1;

SELECT * FROM MISSIONS
WHERE mission_name LIKE "Chiến dịch%" AND budget BETWEEN 100000000 AND 500000000;

SELECT * FROM SOLDIERS
ORDER BY birth_date ASC
LIMIT 3
OFFSET 3;

SELECT s.full_name, u.unit_name, m.mission_name, a.role FROM
SOLDIERS AS s
JOIN UNITS AS u
ON s.unit_id = u.unit_id
JOIN ASSIGNMENTS AS a
ON a.soldier_id = s.soldier_id
JOIN MISSIONS AS m
ON m.mission_id = a.mission_id;

SELECT u.unit_name, SUM(m.budget) FROM
SOLDIERS AS s
JOIN UNITS AS u
ON s.unit_id = u.unit_id
JOIN ASSIGNMENTS AS a
ON a.soldier_id = s.soldier_id
JOIN MISSIONS AS m
ON m.mission_id = a.mission_id
WHERE m.status = 'Completed' AND m.budget > 1000000000
GROUP BY u.unit_id;

SELECT s.*, AVG(t.result_score) FROM
SOLDIERS AS s
JOIN TRAINING_LOG AS t
ON t.soldier_id = s.soldier_id
GROUP BY s.soldier_id
ORDER BY AVG(t.result_score) DESC
LIMIT 1;

CREATE INDEX idx_find_soldiers ON SOLDIERS (full_name, rank_level);

CREATE VIEW vw_UnitSummary AS
SELECT u.unit_name, COUNT(s.unit_id), COUNT(a.mission_id) FROM
	SOLDIERS AS s
	JOIN UNITS AS u
	ON s.unit_id = u.unit_id
	JOIN ASSIGNMENTS AS a
	ON a.soldier_id = s.soldier_id
	JOIN MISSIONS AS m
	ON m.mission_id = a.mission_id
    GROUP BY u.unit_name;

DELIMITER //
CREATE TRIGGER cau11
	AFTER UPDATE ON missions
	FOR EACH ROW
BEGIN
    IF NEW.status = 'Completed' THEN
        INSERT INTO TRAINING_LOG (soldier_id, activity_name, result_score, log_date)
        SELECT a.soldier_id, 'Mission Accomplished', 5.0, CURDATE()
        FROM ASSIGNMENTS AS a
        WHERE a.mission_id = NEW.mission_id;
    END IF;
END
// DELIMITER ;

DELIMITER //
CREATE PROCEDURE cau13(
    IN p_soldier_id INT,
    OUT p_result VARCHAR(50)
)
BEGIN
    DECLARE avg_score DECIMAL(4,2);
    SELECT AVG(result_score)
    INTO avg_score
    FROM TRAINING_LOG
    WHERE soldier_id = p_soldier_id;
    IF avg_score > 8.0 THEN
        SET p_result = 'Excellent';
    ELSEIF avg_score >= 5.0 THEN
        SET p_result = 'Good';
    ELSE
        SET p_result = 'Need Training';
    END IF;
END
// DELIMITER ;