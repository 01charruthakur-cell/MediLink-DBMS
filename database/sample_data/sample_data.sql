
-- SAMPLE DATA: MEDICAL DOCUMENTS

INSERT INTO Medical_Documents
(user_id, document_name, category, file_name, file_type, file_path)
VALUES
(1, 'Blood Test Report', 'Lab Report',
 'blood_test.pdf', 'PDF', '/uploads/blood_test.pdf'),

(2, 'Prescription', 'Prescription',
 'prescription.jpg', 'JPG', '/uploads/prescription.jpg'),

(3, 'MRI Report', 'Scan Report',
 'mri_report.png', 'PNG', '/uploads/mri_report.png');

-- SAMPLE DATA: APPOINTMENTS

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