-- =============================================================
-- Sample Schema — for local development and testing only
-- Mirrors production table structure with anonymized data
-- =============================================================

-- Departments
CREATE TABLE departments (
    department_id   INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    division        VARCHAR(100),
    region          VARCHAR(50),
    manager_name    VARCHAR(100)
);

INSERT INTO departments VALUES
(1, 'Finance',          'Administration', 'Central',  'Jordan Lee'),
(2, 'IT Operations',    'Technology',     'Central',  'Morgan Chen'),
(3, 'Academic Affairs', 'Academic',       'North',    'Riley Park'),
(4, 'Facilities',       'Operations',     'South',    'Casey Kim'),
(5, 'Student Services', 'Academic',       'Central',  'Avery Patel');

-- Programs
CREATE TABLE programs (
    program_id      INT PRIMARY KEY,
    program_name    VARCHAR(100) NOT NULL,
    program_level   VARCHAR(20),
    department_name VARCHAR(100),
    faculty_name    VARCHAR(100)
);

INSERT INTO programs VALUES
(101, 'BS Computer Science',       'Undergraduate', 'IT Operations',    'Faculty of STEM'),
(102, 'MS Data Analytics',         'Graduate',      'IT Operations',    'Faculty of STEM'),
(103, 'BBA Finance',               'Undergraduate', 'Finance',          'Faculty of Business'),
(104, 'MBA',                       'Graduate',      'Finance',          'Faculty of Business'),
(105, 'BA Education',              'Undergraduate', 'Academic Affairs', 'Faculty of Education');

-- Students (anonymized sample)
CREATE TABLE students (
    student_id      VARCHAR(10) PRIMARY KEY,
    gender          VARCHAR(15),
    age_group       VARCHAR(10),
    state_of_origin VARCHAR(50),
    enrollment_date DATE,
    graduation_date DATE,
    withdrawal_date DATE,
    current_status  VARCHAR(20)
);

INSERT INTO students VALUES
('STU-00001', 'Female',     '18-22', 'Texas',      '2022-08-15', '2026-05-10', NULL,         'Active'),
('STU-00002', 'Male',       '23-27', 'California', '2021-08-16', '2025-05-12', NULL,         'Active'),
('STU-00003', 'Non-binary', '18-22', 'New York',   '2020-08-17', '2024-05-08', NULL,         'Graduated'),
('STU-00004', 'Female',     '28+',   'Florida',    '2022-01-10', NULL,         '2023-12-01', 'Withdrawn'),
('STU-00005', 'Male',       '18-22', 'Ohio',       '2023-08-14', '2027-05-11', NULL,         'Active');

-- Enrollments (sample)
CREATE TABLE enrollments (
    enrollment_id       INT PRIMARY KEY,
    student_id          VARCHAR(10),
    program_id          INT,
    academic_year       INT,
    semester            VARCHAR(10),
    credits_attempted   INT,
    credits_earned      INT,
    gpa_semester        DECIMAL(3,2),
    gpa_cumulative      DECIMAL(3,2),
    academic_standing   VARCHAR(20),
    attendance_rate_pct DECIMAL(5,2),
    scholarship_flag    BIT,
    financial_aid_flag  BIT
);

INSERT INTO enrollments VALUES
(1, 'STU-00001', 101, 2024, 'Fall',   15, 15, 3.80, 3.72, 'Good Standing', 96.0, 1, 0),
(2, 'STU-00002', 102, 2024, 'Fall',   12, 12, 3.20, 3.10, 'Good Standing', 88.5, 0, 1),
(3, 'STU-00005', 103, 2024, 'Fall',   15, 10, 1.90, 1.85, 'Probation',     70.0, 0, 1),
(4, 'STU-00001', 101, 2024, 'Spring', 15, 15, 3.90, 3.78, 'Good Standing', 98.0, 1, 0),
(5, 'STU-00002', 102, 2024, 'Spring', 12, 11, 3.00, 3.08, 'Good Standing', 85.0, 0, 1);

-- Tickets (sample)
CREATE TABLE tickets (
    ticket_id           INT PRIMARY KEY,
    service_category    VARCHAR(50),
    priority_level      VARCHAR(10),
    created_at          DATETIME,
    first_response_at   DATETIME,
    resolved_at         DATETIME,
    department_id       INT,
    assigned_agent_id   INT,
    response_time_mins  INT,
    resolution_time_hrs DECIMAL(6,2),
    sla_status          VARCHAR(10),
    current_status      VARCHAR(10)
);

INSERT INTO tickets VALUES
(1001, 'IT Support',  'High',   '2024-03-01 08:00', '2024-03-01 08:25', '2024-03-01 12:00', 2, 201, 25,  4.00, 'Met',      'Closed'),
(1002, 'Facilities',  'Medium', '2024-03-01 09:00', '2024-03-01 10:30', '2024-03-02 09:00', 4, 202, 90,  24.00,'Breached',  'Closed'),
(1003, 'IT Support',  'Critical','2024-03-02 07:00','2024-03-02 07:10', '2024-03-02 10:00', 2, 201, 10,  3.00, 'Met',      'Closed'),
(1004, 'Finance',     'Low',    '2024-03-02 14:00', '2024-03-03 09:00', NULL,               1, 203, 1140, NULL, 'Open',     'Open'),
(1005, 'Facilities',  'High',   '2024-03-03 11:00', '2024-03-03 11:45', '2024-03-04 08:00', 4, 202, 45,  21.00,'Met',      'Closed');

PRINT 'Sample schema loaded successfully.';
