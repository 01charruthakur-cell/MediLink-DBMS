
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
