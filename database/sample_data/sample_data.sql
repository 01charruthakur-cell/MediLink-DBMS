
USE MediLink;

-- ==========================================
-- SAMPLE DATA: USERS
-- ==========================================

INSERT INTO Users (full_name, email, password_hash)
VALUES
('Aarav Sharma', 'aarav@example.com', 'demo_hash_aarav'),
('Diya Patel', 'diya@example.com', 'demo_hash_diya'),
('Rohan Singh', 'rohan@example.com', 'demo_hash_rohan');


-- ==========================================
-- SAMPLE DATA: USER PROFILES
-- ==========================================

INSERT INTO User_Profile
(user_id, date_of_birth, gender, phone_number, location,
 height_cm, weight_kg, blood_group, allergies, chronic_conditions,
 current_medications, past_illnesses, other_notes)
VALUES
(1, '2005-04-12', 'Male', '9876501234', 'Jaipur',
 172.50, 68.00, 'B+', 'Peanuts', 'None',
 'None', 'Chickenpox', 'Fictional sample profile'),

(2, '2006-09-23', 'Female', '9876505678', 'Pune',
 160.00, 54.50, 'O+', 'None', 'Asthma',
 'Inhaler as prescribed', 'None', 'Fictional sample profile'),

(3, '2004-02-18', 'Male', '9876509012', 'Delhi',
 175.00, 72.00, 'A+', 'Dust', 'None',
 'None', 'None', 'Fictional sample profile');


-- ==========================================
-- SAMPLE DATA: EMERGENCY CONTACTS
-- ==========================================

INSERT INTO Emergency_Contacts
(user_id, contact_name, phone_number, relationship, address)
VALUES
(1, 'Rahul Sharma', '9876543210', 'Brother', 'Mohali'),
(1, 'Priya Sharma', '9876501234', 'Mother', 'Chandigarh'),
(2, 'Aman Verma', '9812345670', 'Father', 'Patiala');


-- ==========================================
-- SAMPLE DATA: MEDICAL RECORDS
-- ==========================================

INSERT INTO Medical_Records
(user_id, record_type, doctor_name, doctor_phone,
 record_date, notes)
VALUES
(1, 'Blood Test', 'Dr. Sharma', '9876543210',
 '2026-11-20', 'Normal blood report'),

(1, 'X-Ray', 'Dr. Verma', '9876501234',
 '2026-11-25', 'Chest X-Ray'),

(2, 'ECG', 'Dr. Mehta', '9812345670',
 '2026-11-28', 'ECG report normal');


-- ==========================================
-- SAMPLE DATA: MEDICAL DOCUMENTS
-- ==========================================

INSERT INTO Medical_Documents
(user_id, document_name, category, file_name, file_type, file_path)
VALUES
(1, 'Blood Test Report', 'Lab Report',
 'blood_test.pdf', 'PDF', '/uploads/blood_test.pdf'),

(2, 'Prescription', 'Prescription',
 'prescription.jpg', 'JPG', '/uploads/prescription.jpg'),

(3, 'MRI Report', 'Scan Report',
 'mri_report.png', 'PNG', '/uploads/mri_report.png');


-- ==========================================
-- SAMPLE DATA: APPOINTMENTS
-- ==========================================

INSERT INTO Appointments
(user_id, doctor_name, specialist, appointment_date,
 appointment_time, appointment_type, status)
VALUES
(1, 'Dr. Rahul Sharma', 'Cardiologist',
 '2026-12-10', '10:30:00', 'In-person', 'Scheduled'),

(2, 'Dr. Neha Kapoor', 'Dermatologist',
 '2026-12-12', '14:00:00', 'Online', 'Scheduled'),

(1, 'Dr. Aman Verma', 'General Physician',
 '2026-11-25', '11:00:00', 'In-person', 'Completed'),

(3, 'Dr. Simran Kaur', 'Dentist',
 '2026-12-15', '16:00:00', 'In-person', 'Cancelled');


-- ==========================================
-- SAMPLE DATA: MEDICATIONS
-- ==========================================

INSERT INTO Medications
(user_id, medicine_name, dosage, reminder_enabled)
VALUES
(1, 'Paracetamol', '500 mg', TRUE),
(2, 'Vitamin D', '1000 IU', TRUE),
(3, 'Cetirizine', '10 mg', FALSE),
(1, 'Calcium', '500 mg', TRUE);


-- ==========================================
-- SAMPLE DATA: MEDICATION DOSES
-- ==========================================

INSERT INTO Medication_Doses
(medication_id, dose_time)
VALUES
(1, '08:00:00'),
(1, '20:00:00'),
(2, '09:00:00'),
(3, '21:00:00'),
(4, '08:30:00');


-- ==========================================
-- SAMPLE DATA: INSURANCE POLICIES
-- ==========================================

-- available_amount is calculated automatically
-- by the ValidateInsurancePolicy trigger.

INSERT INTO Insurance_Policies
(user_id, provider_name, plan_name, coverage_amount,
 policy_holder, policy_number, start_date, expiry_date,
 claimed_amount)
VALUES
(1, 'Star Health', 'Family Health Plan', 500000,
 'Aarav Sharma', 'SH1001', '2026-01-01', '2026-12-31',
 50000),

(2, 'HDFC ERGO', 'Health Suraksha', 300000,
 'Diya Patel', 'HE2002', '2026-03-01', '2027-02-28',
 25000),

(3, 'ICICI Lombard', 'Complete Health Plan', 400000,
 'Rohan Singh', 'IC3003', '2026-06-01', '2027-05-31',
 0);
