USE MediLink;

-- ==========================================
-- SAMPLE DATA: USERS (10 RECORDS)
-- ==========================================

INSERT INTO Users (full_name, email, password_hash)
VALUES
('Aarav Sharma', 'aarav@example.com', 'demo_hash_aarav'),
('Diya Patel', 'diya@example.com', 'demo_hash_diya'),
('Rohan Singh', 'rohan@example.com', 'demo_hash_rohan'),
('Ananya Gupta', 'ananya@example.com', 'demo_hash_ananya'),
('Kabir Mehta', 'kabir@example.com', 'demo_hash_kabir'),
('Meera Kapoor', 'meera@example.com', 'demo_hash_meera'),
('Arjun Verma', 'arjun@example.com', 'demo_hash_arjun'),
('Ishita Malhotra', 'ishita@example.com', 'demo_hash_ishita'),
('Vivaan Khanna', 'vivaan@example.com', 'demo_hash_vivaan'),
('Sara Thomas', 'sara@example.com', 'demo_hash_sara');


-- ==========================================
-- SAMPLE DATA: USER PROFILES (10 RECORDS)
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
 'None', 'None', 'Fictional sample profile'),

(4, '2005-07-15', 'Female', '9876501111', 'Mumbai',
 165.00, 58.00, 'AB+', 'Pollen', 'None',
 'None', 'Flu', 'Fictional sample profile'),

(5, '2003-11-08', 'Male', '9876502222', 'Chandigarh',
 178.00, 75.00, 'O-', 'None', 'None',
 'None', 'None', 'Fictional sample profile'),

(6, '2006-01-19', 'Female', '9876503333', 'Bangalore',
 158.00, 52.00, 'A-', 'Dust', 'Migraine',
 'Prescribed medication', 'None', 'Fictional sample profile'),

(7, '2004-06-25', 'Male', '9876504444', 'Lucknow',
 180.00, 80.00, 'B-', 'None', 'None',
 'Dengue', 'None', 'Fictional sample profile'),

(8, '2005-03-14', 'Female', '9876505555', 'Amritsar',
 162.00, 56.00, 'AB-', 'Seafood', 'None',
 'None', 'None', 'Fictional sample profile'),

(9, '2003-12-30', 'Male', '9876506666', 'Hyderabad',
 176.00, 70.00, 'O+', 'None', 'Diabetes',
 'Prescribed medication', 'None', 'Fictional sample profile'),

(10, '2006-08-05', 'Female', '9876507777', 'Kolkata',
 164.00, 57.00, 'B+', 'Pollen', 'None',
 'None', 'Chickenpox', 'Fictional sample profile');


-- ==========================================
-- SAMPLE DATA: EMERGENCY CONTACTS (10 RECORDS)
-- ==========================================

INSERT INTO Emergency_Contacts
(user_id, contact_name, phone_number, relationship, address)
VALUES
(1, 'Rahul Sharma', '9876543210', 'Brother', 'Mohali'),
(1, 'Priya Sharma', '9876501234', 'Mother', 'Chandigarh'),
(2, 'Aman Verma', '9812345670', 'Father', 'Patiala'),
(3, 'Neha Singh', '9812345671', 'Sister', 'Delhi'),
(4, 'Raj Gupta', '9812345672', 'Father', 'Mumbai'),
(5, 'Simran Mehta', '9812345673', 'Mother', 'Chandigarh'),
(6, 'Karan Kapoor', '9812345674', 'Brother', 'Bangalore'),
(7, 'Pooja Verma', '9812345675', 'Wife', 'Lucknow'),
(8, 'Amit Malhotra', '9812345676', 'Father', 'Amritsar'),
(9, 'Riya Khanna', '9812345677', 'Sister', 'Hyderabad');


-- ==========================================
-- SAMPLE DATA: MEDICAL RECORDS (10 RECORDS)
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
 '2026-11-28', 'ECG report normal'),

(3, 'Blood Test', 'Dr. Kapoor', '9812345671',
 '2026-10-15', 'Vitamin levels checked'),

(4, 'MRI Scan', 'Dr. Gupta', '9812345672',
 '2026-09-12', 'Routine MRI examination'),

(5, 'Eye Test', 'Dr. Malhotra', '9812345673',
 '2026-10-20', 'Vision examination completed'),

(6, 'Dental Report', 'Dr. Sharma', '9812345674',
 '2026-11-10', 'Dental checkup completed'),

(7, 'Ultrasound', 'Dr. Verma', '9812345675',
 '2026-08-18', 'Routine ultrasound report'),

(8, 'Blood Test', 'Dr. Mehta', '9812345676',
 '2026-11-05', 'Routine health screening'),

(9, 'X-Ray', 'Dr. Kapoor', '9812345677',
 '2026-10-25', 'Routine X-Ray examination');


-- ==========================================
-- SAMPLE DATA: MEDICAL DOCUMENTS (10 RECORDS)
-- ==========================================

INSERT INTO Medical_Documents
(user_id, document_name, category, file_name, file_type, file_path)
VALUES
(1, 'Blood Test Report', 'Lab Report',
 'blood_test.pdf', 'PDF', '/uploads/blood_test.pdf'),

(2, 'Prescription', 'Prescription',
 'prescription.jpg', 'JPG', '/uploads/prescription.jpg'),

(3, 'MRI Report', 'Scan Report',
 'mri_report.png', 'PNG', '/uploads/mri_report.png'),

(4, 'ECG Report', 'Lab Report',
 'ecg_report.pdf', 'PDF', '/uploads/ecg_report.pdf'),

(5, 'Eye Examination', 'Medical Report',
 'eye_report.jpg', 'JPG', '/uploads/eye_report.jpg'),

(6, 'Dental Prescription', 'Prescription',
 'dental_prescription.pdf', 'PDF', '/uploads/dental_prescription.pdf'),

(7, 'Ultrasound Report', 'Scan Report',
 'ultrasound.png', 'PNG', '/uploads/ultrasound.png'),

(8, 'Health Checkup', 'Lab Report',
 'health_checkup.pdf', 'PDF', '/uploads/health_checkup.pdf'),

(9, 'X-Ray Report', 'Scan Report',
 'xray_report.jpg', 'JPG', '/uploads/xray_report.jpg'),

(10, 'Doctor Prescription', 'Prescription',
 'doctor_prescription.pdf', 'PDF', '/uploads/doctor_prescription.pdf');


-- ==========================================
-- SAMPLE DATA: APPOINTMENTS (10 RECORDS)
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
 '2026-12-15', '16:00:00', 'In-person', 'Cancelled'),

(4, 'Dr. Raj Mehta', 'Neurologist',
 '2026-12-18', '09:30:00', 'Online', 'Scheduled'),

(5, 'Dr. Priya Gupta', 'Orthopedic',
 '2026-11-20', '12:00:00', 'In-person', 'Completed'),

(6, 'Dr. Karan Shah', 'General Physician',
 '2026-12-20', '15:00:00', 'Online', 'Scheduled'),

(7, 'Dr. Pooja Nair', 'Cardiologist',
 '2026-12-22', '11:30:00', 'In-person', 'Scheduled'),

(8, 'Dr. Amit Joshi', 'Dentist',
 '2026-11-28', '10:00:00', 'In-person', 'Cancelled'),

(9, 'Dr. Riya Kapoor', 'Dermatologist',
 '2026-12-25', '13:00:00', 'Online', 'Scheduled');


-- ==========================================
-- SAMPLE DATA: MEDICATIONS (10 RECORDS)
-- ==========================================

INSERT INTO Medications
(user_id, medicine_name, dosage, reminder_enabled)
VALUES
(1, 'Paracetamol', '500 mg', TRUE),
(2, 'Vitamin D', '1000 IU', TRUE),
(3, 'Cetirizine', '10 mg', FALSE),
(1, 'Calcium', '500 mg', TRUE),
(4, 'Vitamin B12', '500 mcg', TRUE),
(5, 'Ibuprofen', '200 mg', FALSE),
(6, 'Iron Supplement', '100 mg', TRUE),
(7, 'Antacid', '10 ml', TRUE),
(8, 'Multivitamin', '1 tablet', FALSE),
(9, 'Metformin', '500 mg', TRUE);


-- ==========================================
-- SAMPLE DATA: MEDICATION DOSES (10 RECORDS)
-- ==========================================

INSERT INTO Medication_Doses
(medication_id, dose_time)
VALUES
(1, '08:00:00'),
(1, '20:00:00'),
(2, '09:00:00'),
(3, '21:00:00'),
(4, '08:30:00'),
(5, '13:00:00'),
(6, '10:00:00'),
(7, '14:00:00'),
(8, '09:30:00'),
(9, '20:30:00');


-- ==========================================
-- SAMPLE DATA: INSURANCE POLICIES (10 RECORDS)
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
 0),

(4, 'Star Health', 'Family Health Plan', 600000,
 'Ananya Gupta', 'SH1004', '2026-02-01', '2027-01-31',
 75000),

(5, 'Care Health', 'Care Advantage', 350000,
 'Kabir Mehta', 'CH1005', '2026-04-01', '2027-03-31',
 30000),

(6, 'Niva Bupa', 'Health Companion', 450000,
 'Meera Kapoor', 'NB1006', '2026-05-01', '2027-04-30',
 50000),

(7, 'Aditya Birla Health', 'Activ Health', 700000,
 'Arjun Verma', 'AB1007', '2026-01-15', '2027-01-14',
 100000),

(8, 'ManipalCigna', 'ProHealth', 250000,
 'Ishita Malhotra', 'MC1008', '2026-07-01', '2027-06-30',
 10000),

(9, 'Tata AIG', 'Medicare', 550000,
 'Vivaan Khanna', 'TA1009', '2026-08-01', '2027-07-31',
 0),

(10, 'Bajaj Allianz', 'Health Guard', 400000,
 'Sara Thomas', 'BA1010', '2026-09-01', '2027-08-31',
 20000);
