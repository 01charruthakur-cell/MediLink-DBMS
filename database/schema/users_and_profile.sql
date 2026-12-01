USE MediLink;

-- Stores account and sign-in information
CREATE TABLE IF NOT EXISTS Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Stores each user's personal and medical profile
CREATE TABLE IF NOT EXISTS User_Profile (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    date_of_birth DATE,
    gender VARCHAR(20),
    phone_number VARCHAR(20),
    location VARCHAR(150),
    height_cm DECIMAL(5,2),
    weight_kg DECIMAL(5,2),
    blood_group VARCHAR(5),
    allergies TEXT,
    chronic_conditions TEXT,
    current_medications TEXT,
    past_illnesses TEXT,
    other_notes TEXT,

    CONSTRAINT fk_user_profile_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- ==========================================
-- STORED PROCEDURE 1: GET USER PROFILE
-- ==========================================

-- Retrieves a user's account and profile details
-- using their user_id.

DROP PROCEDURE IF EXISTS GetUserProfile;

DELIMITER //

CREATE PROCEDURE GetUserProfile(IN p_user_id INT)
BEGIN
    SELECT
        U.user_id,
        U.full_name,
        U.email,
        P.date_of_birth,
        P.gender,
        P.phone_number,
        P.location,
        P.height_cm,
        P.weight_kg,
        P.blood_group,
        P.allergies,
        P.chronic_conditions,
        P.current_medications,
        P.past_illnesses,
        P.other_notes
    FROM Users AS U
    LEFT JOIN User_Profile AS P
        ON U.user_id = P.user_id
    WHERE U.user_id = p_user_id;
END //

DELIMITER ;


-- ==========================================
-- STORED PROCEDURE 2: UPDATE USER PROFILE
-- ==========================================

-- Updates a user's phone number and location.

DROP PROCEDURE IF EXISTS UpdateUserProfileContact;

DELIMITER //

CREATE PROCEDURE UpdateUserProfileContact(
    IN p_user_id INT,
    IN p_phone_number VARCHAR(20),
    IN p_location VARCHAR(150)
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM User_Profile
        WHERE user_id = p_user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User profile not found';
    ELSE
        UPDATE User_Profile
        SET phone_number = p_phone_number,
            location = p_location
        WHERE user_id = p_user_id;
    END IF;
END //

DELIMITER ;


-- ==========================================
-- TRIGGER: VALIDATE USER PROFILE
-- ==========================================

-- Rejects a profile with invalid height, weight
-- or blood group when a profile is inserted.

DROP TRIGGER IF EXISTS ValidateUserProfile;

DELIMITER //

CREATE TRIGGER ValidateUserProfile
BEFORE INSERT ON User_Profile
FOR EACH ROW
BEGIN
    IF NEW.height_cm IS NOT NULL AND NEW.height_cm <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Height must be greater than zero';
    END IF;

    IF NEW.weight_kg IS NOT NULL AND NEW.weight_kg <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Weight must be greater than zero';
    END IF;

    IF NEW.blood_group IS NOT NULL
       AND NEW.blood_group NOT IN
           ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid blood group';
    END IF;
END //

DELIMITER ;