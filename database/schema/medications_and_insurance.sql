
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
    claimed_amount DECIMAL(10,2) DEFAULT 0,
    available_amount DECIMAL(10,2),

    FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
);


-- ==========================================
-- PROCEDURE 1: GET USER MEDICATIONS
-- ==========================================

DELIMITER //

CREATE PROCEDURE GetUserMedications(IN p_user_id INT)
BEGIN

    SELECT medication_id, medicine_name,
           dosage, reminder_enabled
    FROM Medications
    WHERE user_id = p_user_id
    ORDER BY medication_id;

END //


-- ==========================================
-- PROCEDURE 2: GET MEDICATION DOSES
-- ==========================================

CREATE PROCEDURE GetMedicationDoses(IN p_medication_id INT)
BEGIN

    SELECT dose_id, medication_id, dose_time
    FROM Medication_Doses
    WHERE medication_id = p_medication_id
    ORDER BY dose_time;

END //


-- ==========================================
-- PROCEDURE 3: GET USER INSURANCE
-- ==========================================

CREATE PROCEDURE GetUserInsurance(IN p_user_id INT)
BEGIN

    SELECT policy_id, provider_name, plan_name,
           coverage_amount, policy_holder,
           policy_number, start_date, expiry_date,
           claimed_amount, available_amount
    FROM Insurance_Policies
    WHERE user_id = p_user_id
    ORDER BY expiry_date;

END //


-- ==========================================
-- PROCEDURE 4: UPDATE INSURANCE CLAIM
-- WITH EXCEPTION HANDLING
-- ==========================================

CREATE PROCEDURE UpdateInsuranceClaim(
    IN p_policy_id INT,
    IN p_claim_amount DECIMAL(10,2)
)
BEGIN

    DECLARE v_available DECIMAL(10,2);
    DECLARE v_error VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1
            v_error = MESSAGE_TEXT;

        SELECT v_error AS Error_Message;
    END;

    IF p_claim_amount IS NULL OR p_claim_amount <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Claim amount must be greater than zero';

    ELSE

        SELECT available_amount
        INTO v_available
        FROM Insurance_Policies
        WHERE policy_id = p_policy_id;

        IF v_available IS NULL THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insurance policy not found';

        ELSEIF p_claim_amount > v_available THEN

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient insurance balance';

        ELSE

            UPDATE Insurance_Policies
            SET claimed_amount = COALESCE(claimed_amount, 0)
                                 + p_claim_amount,
                available_amount = available_amount
                                   - p_claim_amount
            WHERE policy_id = p_policy_id;

            SELECT 'Claim updated successfully' AS Message;

        END IF;

    END IF;

END //


-- ==========================================
-- CURSOR: CHECK EXPIRING INSURANCE POLICIES
-- ==========================================

CREATE PROCEDURE CheckExpiringPolicies()
BEGIN

    DECLARE v_policy_id INT;
    DECLARE v_expiry_date DATE;
    DECLARE finished INT DEFAULT 0;

    DECLARE policy_cursor CURSOR FOR
        SELECT policy_id, expiry_date
        FROM Insurance_Policies
        WHERE expiry_date BETWEEN CURDATE()
        AND DATE_ADD(CURDATE(), INTERVAL 30 DAY);

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET finished = 1;

    OPEN policy_cursor;

    read_loop: LOOP

        FETCH policy_cursor
        INTO v_policy_id, v_expiry_date;

        IF finished = 1 THEN
            LEAVE read_loop;
        END IF;

        SELECT v_policy_id AS Policy_ID,
               v_expiry_date AS Expiry_Date,
               'Expiring Soon' AS Status;

    END LOOP;

    CLOSE policy_cursor;

END //


-- ==========================================
-- TRIGGER 1: VALIDATE MEDICATION
-- ==========================================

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


-- ==========================================
-- TRIGGER 2: VALIDATE MEDICATION DOSE
-- ==========================================

CREATE TRIGGER ValidateMedicationDose
BEFORE INSERT ON Medication_Doses
FOR EACH ROW
BEGIN

    IF NEW.dose_time IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Dose time cannot be empty';

    END IF;

END //


-- ==========================================
-- TRIGGER 3: VALIDATE INSURANCE POLICY
-- ==========================================

CREATE TRIGGER ValidateInsurancePolicy
BEFORE INSERT ON Insurance_Policies
FOR EACH ROW
BEGIN

    IF NEW.coverage_amount IS NULL
       OR NEW.coverage_amount <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Coverage must be greater than zero';

    END IF;

    IF NEW.start_date IS NOT NULL
       AND NEW.expiry_date IS NOT NULL
       AND NEW.expiry_date < NEW.start_date THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid insurance dates';

    END IF;

    SET NEW.claimed_amount =
        COALESCE(NEW.claimed_amount, 0);

    IF NEW.claimed_amount < 0
       OR NEW.claimed_amount > NEW.coverage_amount THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid claimed amount';

    END IF;

    SET NEW.available_amount =
        NEW.coverage_amount - NEW.claimed_amount;

END //

DELIMITER ;


-- ==========================================
-- EXECUTION
-- ==========================================

CALL GetUserMedications(1);

CALL GetMedicationDoses(1);

CALL GetUserInsurance(1);

CALL UpdateInsuranceClaim(1, 500);

CALL CheckExpiringPolicies();


-- ==========================================
-- CHECK PROCEDURES AND TRIGGERS
-- ==========================================

SHOW TABLES;

SHOW PROCEDURE STATUS
WHERE Db = 'MediLink';

SHOW TRIGGERS;
