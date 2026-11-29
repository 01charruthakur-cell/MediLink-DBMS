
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
