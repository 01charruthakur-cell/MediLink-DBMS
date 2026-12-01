# MEDICATIONS, MEDICATION DOSES & INSURANCE POLICIES

USE MediLink;

-- ==========================================
-- TABLE 1: MEDICATIONS
-- ==========================================

CREATE TABLE Medications (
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

CREATE TABLE Medication_Doses (
    dose_id INT AUTO_INCREMENT PRIMARY KEY,
    medication_id INT,
    dose_time TIME,

    FOREIGN KEY (medication_id)
        REFERENCES Medications(medication_id)
);


-- ==========================================
-- TABLE 3: INSURANCE POLICIES
-- ==========================================

CREATE TABLE Insurance_Policies (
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


-- ==========================================
-- CHECK TABLES
-- ==========================================

SHOW TABLES;

-- Check stored procedures
SHOW PROCEDURE STATUS
WHERE Db = 'MediLink';

-- Check triggers
SHOW TRIGGERS;


