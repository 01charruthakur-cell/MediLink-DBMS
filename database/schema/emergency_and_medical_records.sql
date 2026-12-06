
USE MediLink;

-- ==========================================
-- TABLE 3: EMERGENCY CONTACTS
-- ==========================================

CREATE TABLE IF NOT EXISTS Emergency_Contacts (

    contact_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    contact_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    relationship VARCHAR(50),
    address VARCHAR(255),

    FOREIGN KEY (user_id)
    REFERENCES Users(user_id)
    ON DELETE CASCADE

);


-- ==========================================
-- TABLE 4: MEDICAL RECORDS
-- ==========================================

CREATE TABLE IF NOT EXISTS Medical_Records (

    record_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    record_type VARCHAR(50) NOT NULL,
    doctor_name VARCHAR(100),
    doctor_phone VARCHAR(20),
    record_date DATE NOT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
    REFERENCES Users(user_id)
    ON DELETE CASCADE

);


-- ==========================================
-- STORED PROCEDURE
-- Get all medical records of a user
-- ==========================================

DROP PROCEDURE IF EXISTS GetUserMedicalRecords;

DELIMITER //

CREATE PROCEDURE GetUserMedicalRecords(IN p_user_id INT)

BEGIN

    SELECT *
    FROM Medical_Records
    WHERE user_id = p_user_id;

END //

DELIMITER ;


-- ==========================================
-- STORED FUNCTION
-- Count medical records of a user
-- ==========================================

DROP FUNCTION IF EXISTS CountUserMedicalRecords;

DELIMITER //

CREATE FUNCTION CountUserMedicalRecords(p_user_id INT)

RETURNS INT
READS SQL DATA

BEGIN

    DECLARE total INT;

    SELECT COUNT(*)
    INTO total
    FROM Medical_Records
    WHERE user_id = p_user_id;

    RETURN total;

END //

DELIMITER ;


-- ==========================================
-- TRIGGER
-- Prevent future medical record dates
-- ==========================================

DROP TRIGGER IF EXISTS ValidateMedicalRecordDate;

DELIMITER //

CREATE TRIGGER ValidateMedicalRecordDate

BEFORE INSERT ON Medical_Records
FOR EACH ROW

BEGIN

    IF NEW.record_date > CURDATE() THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Medical record date cannot be in the future';

    END IF;

END //

DELIMITER ;


-- ==========================================
-- VERIFY DATABASE OBJECTS
-- ==========================================

SHOW TABLES;

SHOW PROCEDURE STATUS
WHERE Db = 'MediLink';

SHOW FUNCTION STATUS
WHERE Db = 'MediLink';

SHOW TRIGGERS FROM MediLink;