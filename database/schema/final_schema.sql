-- ============================================================
-- MEDILINK DATABASE - COMPLETE FINAL SCHEMA
-- ============================================================
-- Combined schema from all four project members.
-- Tables are created first, followed by procedures, function and triggers.
-- ============================================================

CREATE DATABASE IF NOT EXISTS MediLink;
USE MediLink;

-- ============================================================
-- PART 1: TABLE CREATION
-- ============================================================
-- MEMBER 1: USERS AND USER PROFILE
-- ============================================================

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

-- ============================================================
-- MEMBER 2: EMERGENCY CONTACTS AND MEDICAL RECORDS
-- ============================================================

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

-- ============================================================
-- MEMBER 3: MEDICAL DOCUMENTS AND APPOINTMENTS
-- ============================================================

-- TABLE 5: MEDICAL_DOCUMENTS

CREATE TABLE IF NOT EXISTS Medical_Documents (
    document_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    document_name VARCHAR(150) NOT NULL,
    category VARCHAR(50),
    file_name VARCHAR(255) NOT NULL,
    file_type VARCHAR(50),
    file_path VARCHAR(500) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_documents_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON DELETE CASCADE
);


-- TABLE 6: APPOINTMENTS

CREATE TABLE IF NOT EXISTS Appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    doctor_name VARCHAR(100) NOT NULL,
    specialist VARCHAR(100),
    appointment_date DATE NOT NULL,
    appointment_time TIME NOT NULL,
    appointment_type VARCHAR(50),
    status VARCHAR(20) DEFAULT 'Scheduled',

    CONSTRAINT fk_appointments_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON DELETE CASCADE,

    CONSTRAINT chk_appointment_status
        CHECK (status IN ('Scheduled', 'Completed', 'Cancelled'))
);

-- ============================================================
-- MEMBER 4: MEDICATIONS, MEDICATION DOSES AND INSURANCE POLICIES
-- ============================================================

-- ==========================================
-- TABLE 1: MEDICATIONS
-- ==========================================

CREATE TABLE IF NOT EXISTS Medications (
    medication_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    medicine_name VARCHAR(100),
    dosage VARCHAR(50),
    reminder_enabled BOOLEAN DEFAULT TRUE,

    FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
);


-- ==========================================
-- TABLE 2: MEDICATION DOSES
-- ==========================================

CREATE TABLE IF NOT EXISTS Medication_Doses (
    dose_id INT AUTO_INCREMENT PRIMARY KEY,
    medication_id INT,
    dose_time TIME,

    FOREIGN KEY (medication_id)
        REFERENCES Medications(medication_id)
);


-- ==========================================
-- TABLE 3: INSURANCE POLICIES
-- ==========================================

CREATE TABLE IF NOT EXISTS Insurance_Policies (
    policy_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    provider_name VARCHAR(100),
    plan_name VARCHAR(100),
    coverage_amount DECIMAL(10,2),
    policy_holder VARCHAR(100),
    policy_number VARCHAR(50),
    start_date DATE,
    expiry_date DATE,
    claimed_amount DECIMAL(10,2),
    available_amount DECIMAL(10,2),

    FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
);

-- ============================================================
-- PART 2: STORED PROCEDURES AND FUNCTION
-- ============================================================
-- MEMBER 1: USERS AND USER PROFILE
-- ============================================================

DROP PROCEDURE IF EXISTS GetUserProfile;
DROP PROCEDURE IF EXISTS UpdateUserProfileContact;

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

-- ============================================================
-- MEMBER 2: EMERGENCY CONTACTS AND MEDICAL RECORDS
-- ============================================================

DROP PROCEDURE IF EXISTS GetUserMedicalRecords;
DROP FUNCTION IF EXISTS CountUserMedicalRecords;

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

-- ============================================================
-- MEMBER 3: MEDICAL DOCUMENTS AND APPOINTMENTS
-- ============================================================

DROP PROCEDURE IF EXISTS GetUserAppointments;
DROP PROCEDURE IF EXISTS CancelAppointment;

-- ==========================================
-- STORED PROCEDURE 1: GET USER APPOINTMENTS
-- ==========================================

-- This procedure retrieves all appointments
-- associated with a particular user_id.
-- Results are sorted by appointment date and time.

DELIMITER //

CREATE PROCEDURE GetUserAppointments(IN p_user_id INT)
BEGIN

    -- Fetch appointment details for the given user
    SELECT 
        appointment_id,
        doctor_name,
        specialist,
        appointment_date,
        appointment_time,
        appointment_type,
        status

    FROM Appointments

    -- Filter appointments belonging to the user
    WHERE user_id = p_user_id

    -- Arrange appointments chronologically
    ORDER BY appointment_date, appointment_time;

END //

DELIMITER ;

-- ==========================================
-- STORED PROCEDURE 2: CANCEL APPOINTMENT
-- ==========================================

-- This procedure cancels an appointment
-- using its appointment_id.
-- It allows cancellation only if the appointment
-- is currently in 'Scheduled' status.

DELIMITER //

CREATE PROCEDURE CancelAppointment(IN p_appointment_id INT)
BEGIN

    -- Variable to store the current appointment status
    DECLARE v_status VARCHAR(20) DEFAULT NULL;

    -- Retrieve the status of the specified appointment
    SELECT status
    INTO v_status
    FROM Appointments
    WHERE appointment_id = p_appointment_id;

    -- Check whether the appointment exists
    IF v_status IS NULL THEN

        -- Raise an error if the appointment is not found
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Appointment not found';

    -- Check whether the appointment is eligible for cancellation
    ELSEIF v_status <> 'Scheduled' THEN

        -- Reject cancellation of completed or already cancelled appointments
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only scheduled appointments can be cancelled';

    ELSE

        -- Update the appointment status to Cancelled
        UPDATE Appointments
        SET status = 'Cancelled'
        WHERE appointment_id = p_appointment_id;

    END IF;

END //

DELIMITER ;

-- ============================================================
-- MEMBER 4: MEDICATIONS, MEDICATION DOSES AND INSURANCE POLICIES
-- ============================================================

DROP PROCEDURE IF EXISTS GetUserMedications;
DROP PROCEDURE IF EXISTS GetMedicationDoses;
DROP PROCEDURE IF EXISTS DeleteMedication;
DROP PROCEDURE IF EXISTS GetUserInsurance;
DROP PROCEDURE IF EXISTS UpdateInsuranceClaim;

-- ==========================================
-- STORED PROCEDURE 1: GET USER MEDICATIONS
-- ==========================================

-- Retrieves all medications belonging to a particular user.

DELIMITER //

CREATE PROCEDURE GetUserMedications(IN p_user_id INT)
BEGIN

    SELECT
        medication_id,
        medicine_name,
        dosage,
        reminder_enabled

    FROM Medications

    WHERE user_id = p_user_id

    ORDER BY medication_id;

END //

DELIMITER ;


-- ==========================================
-- STORED PROCEDURE 2: GET MEDICATION DOSES
-- ==========================================

-- Retrieves all dose timings for a particular medication.

DELIMITER //

CREATE PROCEDURE GetMedicationDoses(IN p_medication_id INT)
BEGIN

    SELECT
        dose_id,
        medication_id,
        dose_time

    FROM Medication_Doses

    WHERE medication_id = p_medication_id

    ORDER BY dose_time;

END //

DELIMITER ;


-- ==========================================
-- STORED PROCEDURE 3: DELETE MEDICATION
-- ==========================================

-- Deletes a medication using its medication_id.
-- Its associated doses are deleted automatically
-- only if ON DELETE CASCADE is enabled on the foreign key.

DELIMITER //

CREATE PROCEDURE DeleteMedication(IN p_medication_id INT)
BEGIN

    -- Check whether the medication exists
    IF NOT EXISTS (
        SELECT 1
        FROM Medications
        WHERE medication_id = p_medication_id
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Medication not found';

    ELSE

        DELETE FROM Medications
        WHERE medication_id = p_medication_id;

    END IF;

END //

DELIMITER ;


-- ==========================================
-- STORED PROCEDURE 4: GET USER INSURANCE
-- ==========================================

-- Retrieves all insurance policies of a particular user.

DELIMITER //

CREATE PROCEDURE GetUserInsurance(IN p_user_id INT)
BEGIN

    SELECT
        policy_id,
        provider_name,
        plan_name,
        coverage_amount,
        policy_holder,
        policy_number,
        start_date,
        expiry_date,
        claimed_amount,
        available_amount

    FROM Insurance_Policies

    WHERE user_id = p_user_id

    ORDER BY expiry_date;

END //

DELIMITER ;


-- ==========================================
-- STORED PROCEDURE 5: UPDATE INSURANCE CLAIM
-- ==========================================

-- Updates the claimed and available amounts
-- for a particular insurance policy.

DELIMITER //

CREATE PROCEDURE UpdateInsuranceClaim(
    IN p_policy_id INT,
    IN p_claim_amount DECIMAL(10,2)
)
BEGIN

    DECLARE v_available_amount DECIMAL(10,2) DEFAULT NULL;

    -- Retrieve the available insurance amount
    SELECT available_amount
    INTO v_available_amount
    FROM Insurance_Policies
    WHERE policy_id = p_policy_id;

    -- Check whether policy exists
    IF v_available_amount IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insurance policy not found';

    -- Validate claim amount
    ELSEIF p_claim_amount <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Claim amount must be greater than zero';

    -- Check whether sufficient balance is available
    ELSEIF p_claim_amount > v_available_amount THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Claim exceeds available insurance amount';

    ELSE

        UPDATE Insurance_Policies

        SET claimed_amount = claimed_amount + p_claim_amount,
            available_amount = available_amount - p_claim_amount

        WHERE policy_id = p_policy_id;

    END IF;

END //

DELIMITER ;

-- ============================================================
-- PART 3: TRIGGERS
-- ============================================================
-- MEMBER 1: USERS AND USER PROFILE
-- ============================================================

DROP TRIGGER IF EXISTS ValidateUserProfile;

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

-- ============================================================
-- MEMBER 2: EMERGENCY CONTACTS AND MEDICAL RECORDS
-- ============================================================

DROP TRIGGER IF EXISTS ValidateMedicalRecordDate;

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

-- ============================================================
-- MEMBER 3: MEDICAL DOCUMENTS AND APPOINTMENTS
-- ============================================================

DROP TRIGGER IF EXISTS ValidateAppointmentDate;
DROP TRIGGER IF EXISTS ValidateAppointmentStatus;

-- ==========================================
-- TRIGGER 1: VALIDATE APPOINTMENT DATE
-- ==========================================

-- This trigger executes automatically before
-- a new appointment is inserted into the table.
-- It prevents scheduled appointments from being
-- booked for a date or time in the past.
-- Completed and cancelled historical appointments
-- are allowed.

DELIMITER //

CREATE TRIGGER ValidateAppointmentDate
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN

    -- Validate the date and time only for scheduled appointments
    IF NEW.status = 'Scheduled'

       -- Check if the appointment date is in the past
       AND (NEW.appointment_date < CURDATE()

            -- If the date is today, check whether the time has passed
            OR (NEW.appointment_date = CURDATE()
                AND NEW.appointment_time <= CURTIME())) THEN

        -- Reject the insertion with a custom error
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Scheduled appointments must be in the future';

    END IF;

END //

DELIMITER ;

-- ==========================================
-- TRIGGER 2: VALIDATE APPOINTMENT STATUS
-- ==========================================

-- This trigger executes automatically before
-- an appointment record is updated.
-- It ensures that the new status is one of the
-- permitted values: Scheduled, Completed or Cancelled.

DELIMITER //

CREATE TRIGGER ValidateAppointmentStatus
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    -- Check whether the updated status is valid
    IF NEW.status NOT IN ('Scheduled', 'Completed', 'Cancelled') THEN

        -- Reject the update with a custom error
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid appointment status';

    END IF;

END //

DELIMITER ;

-- ============================================================
-- MEMBER 4: MEDICATIONS, MEDICATION DOSES AND INSURANCE POLICIES
-- ============================================================

DROP TRIGGER IF EXISTS ValidateMedication;
DROP TRIGGER IF EXISTS ValidateMedicationDose;
DROP TRIGGER IF EXISTS ValidateInsurancePolicy;
DROP TRIGGER IF EXISTS ValidateInsuranceUpdate;

-- ==========================================
-- TRIGGER 1: VALIDATE MEDICATION
-- ==========================================

-- Executes before inserting a new medication.
-- Ensures that the medicine name and dosage
-- are not empty.

DELIMITER //

CREATE TRIGGER ValidateMedication
BEFORE INSERT ON Medications
FOR EACH ROW
BEGIN

    IF NEW.medicine_name IS NULL
       OR TRIM(NEW.medicine_name) = '' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Medicine name cannot be empty';

    END IF;

    IF NEW.dosage IS NULL
       OR TRIM(NEW.dosage) = '' THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Dosage cannot be empty';

    END IF;

END //

DELIMITER ;


-- ==========================================
-- TRIGGER 2: VALIDATE MEDICATION DOSE
-- ==========================================

-- Executes before inserting a medication dose.
-- Ensures that the dose timing is provided.

DELIMITER //

CREATE TRIGGER ValidateMedicationDose
BEFORE INSERT ON Medication_Doses
FOR EACH ROW
BEGIN

    IF NEW.dose_time IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Dose time cannot be empty';

    END IF;

END //

DELIMITER ;


-- ==========================================
-- TRIGGER 3: VALIDATE INSURANCE POLICY
-- ==========================================

-- Executes before inserting an insurance policy.
-- Checks coverage, dates and claim amounts.

DELIMITER //

CREATE TRIGGER ValidateInsurancePolicy
BEFORE INSERT ON Insurance_Policies
FOR EACH ROW
BEGIN

    -- Validate coverage amount
    IF NEW.coverage_amount IS NULL
       OR NEW.coverage_amount <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Coverage amount must be greater than zero';

    END IF;

    -- Validate insurance dates
    IF NEW.start_date IS NOT NULL
       AND NEW.expiry_date IS NOT NULL
       AND NEW.expiry_date < NEW.start_date THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Expiry date cannot be before start date';

    END IF;

    -- Validate claimed amount
    IF NEW.claimed_amount < 0
       OR NEW.claimed_amount > NEW.coverage_amount THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid claimed amount';

    END IF;

    -- Automatically calculate available amount
    SET NEW.available_amount =
        NEW.coverage_amount - COALESCE(NEW.claimed_amount, 0);

END //

DELIMITER ;


-- ==========================================
-- TRIGGER 4: VALIDATE INSURANCE UPDATE
-- ==========================================

-- Executes before updating an insurance policy.
-- Prevents invalid claim amounts and dates.

DELIMITER //

CREATE TRIGGER ValidateInsuranceUpdate
BEFORE UPDATE ON Insurance_Policies
FOR EACH ROW
BEGIN

    -- Ensure claimed amount is valid
    IF NEW.claimed_amount < 0
       OR NEW.claimed_amount > NEW.coverage_amount THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid claimed amount';

    END IF;

    -- Ensure available amount is valid
    IF NEW.available_amount < 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Available amount cannot be negative';

    END IF;

    -- Validate insurance dates
    IF NEW.expiry_date < NEW.start_date THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Expiry date cannot be before start date';

    END IF;

END //

DELIMITER ;

-- ============================================================
-- PART 4: FINAL VERIFICATION
-- ============================================================

SHOW TABLES;

SHOW PROCEDURE STATUS WHERE Db = 'MediLink';

SHOW FUNCTION STATUS WHERE Db = 'MediLink';

SHOW TRIGGERS FROM MediLink;