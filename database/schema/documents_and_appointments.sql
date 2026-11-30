
-- ==========================================
-- MEDICAL DOCUMENTS & APPOINTMENTS
-- ==========================================

-- TABLE 5: MEDICAL_DOCUMENTS

CREATE TABLE Medical_Documents (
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

CREATE TABLE Appointments (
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