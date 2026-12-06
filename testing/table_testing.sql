
-- ============================================================
--                 MEDILINK DATABASE TESTING
-- ============================================================



-- ############################################################
-- MEMBER 1: USERS & USER PROFILES
-- ############################################################


-- ------------------------------------------------------------
-- 1. TABLE STRUCTURE, DISPLAY AND FILTERING TESTS
-- ------------------------------------------------------------

-- ==========================================
-- USERS & USER PROFILES
-- ==========================================

USE MediLink;

-- TEST 1: CHECK ALL TABLES
SHOW TABLES;


-- TEST 2: CHECK TABLE STRUCTURES
DESCRIBE Users;
DESCRIBE User_Profile;


-- TEST 3: DISPLAY ALL USERS
SELECT *
FROM Users;


-- TEST 4: DISPLAY ALL USER PROFILES
SELECT *
FROM User_Profile;


-- TEST 5: JOIN USERS WITH THEIR PROFILES
SELECT
    U.user_id,
    U.full_name,
    U.email,
    P.date_of_birth,
    P.gender,
    P.phone_number,
    P.blood_group
FROM Users U
JOIN User_Profile P
    ON U.user_id = P.user_id;


-- TEST 6: CHECK THAT EACH USER HAS ONLY ONE PROFILE
SELECT
    user_id,
    COUNT(*) AS profile_count
FROM User_Profile
GROUP BY user_id;


-- ------------------------------------------------------------
-- 2. UPDATE AND CONSTRAINT TESTS
-- ------------------------------------------------------------

-- TEST 7: TEST PROFILE UPDATE SAFELY
START TRANSACTION;

UPDATE User_Profile
SET location = 'Test Location'
WHERE user_id = 1;

SELECT user_id, location
FROM User_Profile
WHERE user_id = 1;

ROLLBACK;


-- TEST 8: TEST DUPLICATE PROFILE FOR THE SAME USER
-- EXPECTED RESULT: UNIQUE CONSTRAINT ERROR
-- User ID 1 already has a profile

INSERT INTO User_Profile (user_id)
VALUES (1);


-- TEST 9: TEST PROFILE WITH A NON-EXISTENT USER ID
-- EXPECTED RESULT: FOREIGN KEY CONSTRAINT ERROR

INSERT INTO User_Profile (user_id)
VALUES (999999);


-- TEST 10: TEST DUPLICATE USER EMAIL
-- EXPECTED RESULT: UNIQUE CONSTRAINT ERROR
-- This email already belongs to an existing user

INSERT INTO Users (full_name, email, password_hash)
VALUES ('Test User', 'aarav@example.com', 'demo_hash_test');


-- ------------------------------------------------------------
-- 3. STORED PROCEDURE TESTING
-- ------------------------------------------------------------

-- ==========================================
-- USERS & USER PROFILES: PROCEDURE TESTS
-- ==========================================

-- TEST: Retrieve a user's profile
CALL GetUserProfile(1);


-- TEST: Update profile contact details
CALL UpdateUserProfileContact(1, '9876501234', 'Jaipur');

SELECT user_id, phone_number, location
FROM User_Profile
WHERE user_id = 1;


-- ------------------------------------------------------------
-- 4. TRIGGER TESTING
-- ------------------------------------------------------------

-- TEST: Trigger rejects invalid height
-- EXPECTED: Error: Height must be greater than zero
-- Use an existing user who does not have a profile yet.

INSERT INTO User_Profile (user_id, height_cm)
VALUES (4, 0);




-- ############################################################
-- MEMBER 2: EMERGENCY CONTACTS & MEDICAL RECORDS
-- ############################################################


-- ------------------------------------------------------------
-- 1. TABLE STRUCTURE, DISPLAY AND FILTERING TESTS
-- ------------------------------------------------------------

-- ==========================================
-- EMERGENCY CONTACTS & MEDICAL RECORDS
-- ==========================================


-- TEST 1: CHECK ALL TABLES

SHOW TABLES;


-- TEST 2: CHECK TABLE STRUCTURES

DESCRIBE Emergency_Contacts;

DESCRIBE Medical_Records;


-- TEST 3: DISPLAY ALL EMERGENCY CONTACTS

SELECT *
FROM Emergency_Contacts;


-- TEST 4: DISPLAY ALL MEDICAL RECORDS

SELECT *
FROM Medical_Records;


-- TEST 5: FILTER MEDICAL RECORDS BY USER

SELECT *
FROM Medical_Records
WHERE user_id = 1;


-- TEST 6: FILTER MEDICAL RECORDS BY TYPE

SELECT *
FROM Medical_Records
WHERE record_type = 'Blood Test';


-- ------------------------------------------------------------
-- 2. JOIN TESTING
-- ------------------------------------------------------------

-- TEST 7: JOIN USERS WITH EMERGENCY CONTACTS

SELECT
    U.user_id,
    U.full_name,
    E.contact_name,
    E.phone_number,
    E.relationship
FROM Users U
JOIN Emergency_Contacts E
    ON U.user_id = E.user_id;


-- TEST 8: JOIN USERS WITH MEDICAL RECORDS

SELECT
    U.user_id,
    U.full_name,
    M.record_type,
    M.doctor_name,
    M.record_date,
    M.notes
FROM Users U
JOIN Medical_Records M
    ON U.user_id = M.user_id;


-- ------------------------------------------------------------
-- 3. UPDATE AND CONSTRAINT TESTS
-- ------------------------------------------------------------

-- TEST 9: TEST MEDICAL RECORD UPDATE SAFELY

START TRANSACTION;

UPDATE Medical_Records
SET notes = 'Testing update'
WHERE record_id = 1;

SELECT *
FROM Medical_Records
WHERE record_id = 1;

ROLLBACK;


-- TEST 10: TEST INVALID USER ID
-- EXPECTED RESULT: FOREIGN KEY CONSTRAINT ERROR

INSERT INTO Emergency_Contacts
(user_id, contact_name, phone_number, relationship)
VALUES
(999999, 'Test Contact', '9876543210', 'Friend');


-- ------------------------------------------------------------
-- 4. STORED PROCEDURE AND FUNCTION TESTING
-- ------------------------------------------------------------

-- ==========================================
-- PROCEDURES AND FUNCTIONS TESTING
-- ==========================================


-- TEST 11: TEST STORED PROCEDURE
-- Get medical records of a particular user

CALL GetUserMedicalRecords(1);


-- TEST 12: TEST STORED FUNCTION
-- Count medical records of a particular user

SELECT CountUserMedicalRecords(1)
AS total_medical_records;


-- ------------------------------------------------------------
-- 5. TRIGGER TESTING
-- ------------------------------------------------------------

-- ==========================================
-- TRIGGER TESTING
-- ==========================================


-- TEST 13: TEST INVALID MEDICAL RECORD DATE
-- EXPECTED RESULT: TRIGGER ERROR
-- Medical record date cannot be in the future

INSERT INTO Medical_Records
(user_id, record_type, doctor_name, record_date)
VALUES
(1, 'Future Test', 'Dr. Test', '2030-01-01');


-- TEST 14: TEST VALID MEDICAL RECORD DATE

INSERT INTO Medical_Records
(user_id, record_type, doctor_name, record_date)
VALUES
(1, 'Valid Test', 'Dr. Test', '2026-11-30');


-- ------------------------------------------------------------
-- 6. VERIFICATION QUERIES
-- ------------------------------------------------------------

-- ==========================================
-- VERIFICATION QUERIES
-- ==========================================


-- VERIFY STORED PROCEDURE

SHOW PROCEDURE STATUS
WHERE Db = 'MediLink';


-- VERIFY STORED FUNCTION

SHOW FUNCTION STATUS
WHERE Db = 'MediLink';


-- VERIFY TRIGGER

SHOW TRIGGERS FROM MediLink;




-- ############################################################
-- MEMBER 3: MEDICAL DOCUMENTS & APPOINTMENTS
-- ############################################################


-- ------------------------------------------------------------
-- 1. TABLE STRUCTURE, DISPLAY AND FILTERING TESTS
-- ------------------------------------------------------------

-- ==========================================
-- MEDICAL DOCUMENTS & APPOINTMENTS
-- ==========================================


-- TEST 1: CHECK ALL TABLES
SHOW TABLES;


-- TEST 2: CHECK TABLE STRUCTURES
DESCRIBE Medical_Documents;
DESCRIBE Appointments;


-- TEST 3: DISPLAY ALL MEDICAL DOCUMENTS
SELECT *
FROM Medical_Documents;


-- TEST 4: DISPLAY ALL APPOINTMENTS
SELECT *
FROM Appointments;


-- TEST 5: FILTER SCHEDULED APPOINTMENTS
SELECT *
FROM Appointments
WHERE status = 'Scheduled';


-- TEST 6: FILTER APPOINTMENTS BY DATE
SELECT *
FROM Appointments
WHERE appointment_date = '2026-12-10';


-- ------------------------------------------------------------
-- 2. JOIN TESTING
-- ------------------------------------------------------------

-- TEST 7: JOIN USERS WITH APPOINTMENTS
SELECT
    U.user_id,
    U.full_name,
    A.doctor_name,
    A.specialist,
    A.appointment_date,
    A.appointment_time,
    A.appointment_type,
    A.status
FROM Users U
JOIN Appointments A
    ON U.user_id = A.user_id;


-- ------------------------------------------------------------
-- 3. UPDATE AND CONSTRAINT TESTS
-- ------------------------------------------------------------

-- TEST 8: TEST APPOINTMENT STATUS UPDATE SAFELY
START TRANSACTION;

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 1;

SELECT *
FROM Appointments
WHERE appointment_id = 1;

ROLLBACK;


-- TEST 9: TEST INVALID APPOINTMENT STATUS
-- EXPECTED RESULT: CHECK CONSTRAINT ERROR
-- 'Pending' is not an allowed status

INSERT INTO Appointments
(user_id, doctor_name, specialist, appointment_date,
 appointment_time, appointment_type, status)
VALUES
(1, 'Dr. Test', 'Testing',
 '2026-12-15', '10:00:00', 'Online', 'Pending');


-- TEST 10: TEST INVALID USER ID
-- EXPECTED RESULT: FOREIGN KEY CONSTRAINT ERROR
-- User ID 999999 does not exist

INSERT INTO Appointments
(user_id, doctor_name, specialist, appointment_date,
 appointment_time, appointment_type, status)
VALUES
(999999, 'Dr. Test', 'Testing',
 '2026-12-15', '10:00:00', 'Online', 'Scheduled');


-- ------------------------------------------------------------
-- 4. STORED PROCEDURE TESTING
-- ------------------------------------------------------------

-- ==========================================
-- PROCEDURES AND TRIGGERS TESTING
-- ==========================================

USE MediLink;


-- ==========================================
-- 1. TESTING STORED PROCEDURE:
-- GetUserAppointments
-- ==========================================

-- Purpose:
-- To retrieve all appointments belonging
-- to a particular user.

-- Test Case 1: Retrieve appointments of user_id 1

CALL GetUserAppointments(1);

-- Expected Result:
-- All appointments of user_id 1 should be displayed
-- in chronological order.


-- ==========================================
-- 2. TESTING STORED PROCEDURE:
-- CancelAppointment
-- ==========================================

-- Purpose:
-- To cancel an appointment only if its status
-- is currently 'Scheduled'.

-- Test Case 1: Cancel a scheduled appointment

-- First, check the current appointment status.
SELECT appointment_id, status
FROM Appointments
WHERE appointment_id = 1;

-- Cancel the appointment.
CALL CancelAppointment(1);

-- Verify that the status has changed to Cancelled.
SELECT appointment_id, status
FROM Appointments
WHERE appointment_id = 1;

-- Expected Result:
-- The appointment status should become 'Cancelled'.


-- Test Case 2: Try cancelling the same appointment again.

CALL CancelAppointment(1);

-- Expected Result:
-- An error should be generated because
-- only scheduled appointments can be cancelled.


-- ------------------------------------------------------------
-- 5. TRIGGER TESTING
-- ------------------------------------------------------------

-- ==========================================
-- 3. TESTING TRIGGER:
-- ValidateAppointmentDate
-- ==========================================

-- Purpose:
-- To prevent insertion of scheduled appointments
-- with past dates or times.

-- Test Case 1: Insert a past scheduled appointment.

INSERT INTO Appointments
(user_id, doctor_name, specialist, appointment_date,
 appointment_time, appointment_type, status)
VALUES
(1, 'Dr. Test', 'Cardiologist',
 '2020-01-01', '10:00:00', 'In-person', 'Scheduled');

-- Expected Result:
-- The trigger should reject the insertion
-- and display the error:
-- 'Scheduled appointments must be in the future'.


-- Test Case 2: Insert a future scheduled appointment.

INSERT INTO Appointments
(user_id, doctor_name, specialist, appointment_date,
 appointment_time, appointment_type, status)
VALUES
(1, 'Dr. Test', 'Cardiologist',
 '2027-12-15', '10:00:00', 'In-person', 'Scheduled');

-- Expected Result:
-- The appointment should be inserted successfully.


-- ==========================================
-- 4. TESTING TRIGGER:
-- ValidateAppointmentStatus
-- ==========================================

-- Purpose:
-- To ensure that appointment status is updated
-- only to permitted values.

-- Test Case 1: Update status with a valid value.

UPDATE Appointments
SET status = 'Completed'
WHERE appointment_id = 1;

-- Expected Result:
-- The update should execute successfully.


-- Test Case 2: Update status with an invalid value.

UPDATE Appointments
SET status = 'Pending'
WHERE appointment_id = 1;

-- Expected Result:
-- The trigger should reject the update
-- and display the error:
-- 'Invalid appointment status'.


-- ------------------------------------------------------------
-- 6. VERIFICATION QUERIES
-- ------------------------------------------------------------

-- ==========================================
-- 5. VERIFICATION QUERIES
-- ==========================================

-- Verify stored procedures.

SHOW PROCEDURE STATUS
WHERE Db = 'MediLink';

-- Verify triggers.

SHOW TRIGGERS FROM MediLink;




-- ############################################################
-- MEMBER 4: MEDICATIONS, MEDICATION DOSES & INSURANCE POLICIES
-- ############################################################


-- ------------------------------------------------------------
-- 1. TABLE STRUCTURE, DISPLAY AND FILTERING TESTS
-- ------------------------------------------------------------

-- ==========================================
-- MEDICATIONS, MEDICATION DOSES & INSURANCE
-- ==========================================


-- TEST 1: CHECK ALL TABLES
SHOW TABLES;


-- TEST 2: CHECK TABLE STRUCTURES
DESCRIBE Medications;
DESCRIBE Medication_Doses;
DESCRIBE Insurance_Policies;


-- TEST 3: DISPLAY ALL MEDICATIONS
SELECT *
FROM Medications;


-- TEST 4: DISPLAY ALL MEDICATION DOSES
SELECT *
FROM Medication_Doses;


-- TEST 5: DISPLAY ALL INSURANCE POLICIES
SELECT *
FROM Insurance_Policies;


-- TEST 6: FILTER MEDICATIONS WITH REMINDERS ENABLED
SELECT *
FROM Medications
WHERE reminder_enabled = TRUE;


-- TEST 7: FILTER INSURANCE POLICIES BY PROVIDER
SELECT *
FROM Insurance_Policies
WHERE provider_name = 'Star Health';


-- ------------------------------------------------------------
-- 2. JOIN TESTING
-- ------------------------------------------------------------

-- TEST 8: JOIN MEDICATIONS WITH MEDICATION DOSES
SELECT
    M.medication_id,
    M.medicine_name,
    M.dosage,
    D.dose_time
FROM Medications M
JOIN Medication_Doses D
    ON M.medication_id = D.medication_id;


-- TEST 9: JOIN USERS WITH INSURANCE POLICIES
SELECT
    U.user_id,
    U.full_name,
    I.provider_name,
    I.plan_name,
    I.policy_number,
    I.coverage_amount
FROM Users U
JOIN Insurance_Policies I
    ON U.user_id = I.user_id;


-- ------------------------------------------------------------
-- 3. UPDATE AND CONSTRAINT TESTS
-- ------------------------------------------------------------

-- TEST 10: TEST MEDICATION UPDATE SAFELY
START TRANSACTION;

UPDATE Medications
SET reminder_enabled = FALSE
WHERE medication_id = 1;

SELECT *
FROM Medications
WHERE medication_id = 1;

ROLLBACK;


-- TEST 11: TEST INVALID MEDICATION ID
-- EXPECTED RESULT: FOREIGN KEY CONSTRAINT ERROR

INSERT INTO Medication_Doses
(medication_id, dose_time)
VALUES
(999999, '10:00:00');


-- TEST 12: TEST INVALID USER ID
-- EXPECTED RESULT: FOREIGN KEY CONSTRAINT ERROR

INSERT INTO Insurance_Policies
(user_id, provider_name, plan_name, coverage_amount,
 policy_holder, policy_number, claimed_amount, available_amount)
VALUES
(999999, 'Test Insurance', 'Test Plan', 100000,
 'Test User', 'TEST999', 0, 100000);
