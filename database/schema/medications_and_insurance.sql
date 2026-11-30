USE MediLink;

-- 1. Medications
CREATE TABLE Medications (
    medication_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    medicine_name VARCHAR(100),
    dosage VARCHAR(50),
    reminder_enabled BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- 2. Medication Doses
CREATE TABLE Medication_Doses (
    dose_id INT AUTO_INCREMENT PRIMARY KEY,
    medication_id INT,
    dose_time TIME,
    FOREIGN KEY (medication_id) REFERENCES Medications(medication_id)
);

-- 3. Insurance Policies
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
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

-- Check tables
SHOW TABLES;