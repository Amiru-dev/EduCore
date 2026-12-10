-- School Management System Database
-- EduCore School Management System
-- MySQL Database Schema (3NF)

-- Create Database
CREATE DATABASE IF NOT EXISTS school_management_db;
USE school_management_db;

-- ============================================
-- DROP EXISTING TABLES (in correct order to respect foreign keys)
-- ============================================

-- Drop tables with foreign keys first (children before parents)
DROP TABLE IF EXISTS book_issue;
DROP TABLE IF EXISTS book;
DROP TABLE IF EXISTS finance;
DROP TABLE IF EXISTS event;
DROP TABLE IF EXISTS student_transport;
DROP TABLE IF EXISTS transport_route;
DROP TABLE IF EXISTS vehicle;
DROP TABLE IF EXISTS fee;
DROP TABLE IF EXISTS result;
DROP TABLE IF EXISTS exam;
DROP TABLE IF EXISTS teacher_subject;
DROP TABLE IF EXISTS subject;
DROP TABLE IF EXISTS teacher_class;
DROP TABLE IF EXISTS teacher_leave;
DROP TABLE IF EXISTS teacher_attendance;
DROP TABLE IF EXISTS teacher;
DROP TABLE IF EXISTS student_attendance;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS guardian;

-- Drop lookup tables
DROP TABLE IF EXISTS vehicle_status;
DROP TABLE IF EXISTS vehicle_type;
DROP TABLE IF EXISTS event_status;
DROP TABLE IF EXISTS transaction_type;
DROP TABLE IF EXISTS fee_type;
DROP TABLE IF EXISTS leave_type;
DROP TABLE IF EXISTS exam_type;
DROP TABLE IF EXISTS teacher_status;
DROP TABLE IF EXISTS teacher_type;
DROP TABLE IF EXISTS grade;
DROP TABLE IF EXISTS book_category;
DROP TABLE IF EXISTS user;
DROP TABLE IF EXISTS user_type;

-- ============================================
-- USER MANAGEMENT TABLES
-- ============================================

-- User Type Lookup Table
CREATE TABLE IF NOT EXISTS user_type (
    user_type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default user types
INSERT IGNORE INTO user_type (type_name, description) VALUES 
('Admin', 'System Administrator with full access'),
('Teacher', 'Teacher with limited access'),
('Student', 'Student with view-only access');

-- User Authentication Table
CREATE TABLE IF NOT EXISTS user (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    user_type_id INT NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP NULL,
    FOREIGN KEY (user_type_id) REFERENCES user_type(user_type_id) ON DELETE CASCADE
);

-- ============================================
-- STUDENT MANAGEMENT TABLES
-- ============================================

-- Grade/Class Lookup Table
CREATE TABLE IF NOT EXISTS grade (
    grade_id INT PRIMARY KEY AUTO_INCREMENT,
    grade_name VARCHAR(50) NOT NULL,
    section VARCHAR(10),
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_grade_section (grade_name, section)
);

-- Insert default grades
INSERT IGNORE INTO grade (grade_name, section) VALUES 
('Grade 6', 'A'), ('Grade 6', 'B'), ('Grade 6', 'C'),
('Grade 7', 'A'), ('Grade 7', 'B'), ('Grade 7', 'C'),
('Grade 8', 'A'), ('Grade 8', 'B'), ('Grade 8', 'C'),
('Grade 9', 'A'), ('Grade 9', 'B'), ('Grade 9', 'C'),
('Grade 10', 'A'), ('Grade 10', 'B'), ('Grade 10', 'C'),
('Grade 11', 'A'), ('Grade 11', 'B'), ('Grade 11', 'C'),
('Grade 12', 'A'), ('Grade 12', 'B'), ('Grade 12', 'C'),
('Grade 13', 'A'), ('Grade 13', 'B'), ('Grade 13', 'C');

-- Guardian/Parent Table
CREATE TABLE IF NOT EXISTS guardian (
    guardian_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    nic VARCHAR(20) UNIQUE,
    relationship VARCHAR(50) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    address TEXT,
    occupation VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Student Table
CREATE TABLE IF NOT EXISTS student (
    student_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    dob DATE NOT NULL,
    gender ENUM('Male', 'Female') NOT NULL,
    nic VARCHAR(20) UNIQUE,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    grade_id INT NOT NULL,
    guardian_id INT NOT NULL,
    user_id INT,
    registration_date DATE NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    photo_path VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (grade_id) REFERENCES grade(grade_id) ON DELETE CASCADE,
    FOREIGN KEY (guardian_id) REFERENCES guardian(guardian_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES user(user_id) ON DELETE SET NULL
);

-- Student Attendance Table
CREATE TABLE IF NOT EXISTS student_attendance (
    attendance_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20) NOT NULL,
    date_time DATETIME NOT NULL,
    attendance_date DATE NOT NULL,
    status ENUM('Present', 'Absent', 'Late') NOT NULL,
    check_in_time TIME,
    check_out_time TIME,
    remarks TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    UNIQUE KEY unique_attendance (student_id, attendance_date)
);

-- ============================================
-- TEACHER/STAFF MANAGEMENT TABLES
-- ============================================

-- Teacher Type Lookup Table
CREATE TABLE IF NOT EXISTS teacher_type (
    teacher_type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default teacher types
INSERT IGNORE INTO teacher_type (type_name, description) VALUES 
('Teacher', 'Regular Teacher'),
('Principal', 'School Principal'),
('Office Staff', 'Administrative Staff'),
('Support Staff', 'Support Staff');

-- Teacher Status Lookup Table
CREATE TABLE IF NOT EXISTS teacher_status (
    status_id INT PRIMARY KEY AUTO_INCREMENT,
    status_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default teacher statuses
INSERT IGNORE INTO teacher_status (status_name, description) VALUES 
('Active', 'Currently employed'),
('Inactive', 'Not currently employed'),
('On Leave', 'On leave of absence'),
('Retired', 'Retired from service');

-- Teacher/Staff Table
CREATE TABLE IF NOT EXISTS teacher (
    teacher_id INT PRIMARY KEY AUTO_INCREMENT,
    NIC VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    dob DATE NOT NULL,
    gender ENUM('Male', 'Female') NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    teacher_type_id INT NOT NULL,
    username VARCHAR(100) UNIQUE,
    password VARCHAR(255),
    salary DECIMAL(10, 2) NOT NULL,
    hire_date DATE NOT NULL,
    status_id INT NOT NULL,
    user_id INT,
    photo_path VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_type_id) REFERENCES teacher_type(teacher_type_id) ON DELETE CASCADE,
    FOREIGN KEY (status_id) REFERENCES teacher_status(status_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES user(user_id) ON DELETE SET NULL
);

-- Teacher Attendance Table (QR Scanning)
CREATE TABLE IF NOT EXISTS teacher_attendance (
    attendance_id INT PRIMARY KEY AUTO_INCREMENT,
    teacher_NIC VARCHAR(20) NOT NULL,
    date_time DATETIME NOT NULL,
    attendance_date DATE NOT NULL,
    check_in TIME NOT NULL,
    check_out TIME,
    duration INT COMMENT 'Duration in minutes',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_NIC) REFERENCES teacher(NIC) ON DELETE CASCADE,
    UNIQUE KEY unique_teacher_attendance (teacher_NIC, attendance_date)
);

-- Leave Type Lookup Table
CREATE TABLE IF NOT EXISTS leave_type (
    leave_type_id INT PRIMARY KEY AUTO_INCREMENT,
    leave_type_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    max_days INT DEFAULT 30,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default leave types
INSERT IGNORE INTO leave_type (leave_type_name, description, max_days) VALUES 
('Sick Leave', 'Medical leave', 14),
('Casual Leave', 'Personal leave', 7),
('Annual Leave', 'Yearly vacation', 30),
('Maternity Leave', 'Maternity leave', 84),
('Paternity Leave', 'Paternity leave', 7);

-- Teacher Leave Table
CREATE TABLE IF NOT EXISTS teacher_leave (
    leave_id INT PRIMARY KEY AUTO_INCREMENT,
    teacher_NIC VARCHAR(20) NOT NULL,
    leave_type_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    reason TEXT,
    status ENUM('Pending', 'Approved', 'Rejected') DEFAULT 'Pending',
    approved_by VARCHAR(100),
    approved_date TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_NIC) REFERENCES teacher(NIC) ON DELETE CASCADE,
    FOREIGN KEY (leave_type_id) REFERENCES leave_type(leave_type_id) ON DELETE CASCADE
);

-- ============================================
-- EXAM & RESULTS TABLES
-- ============================================

-- Subject Table
CREATE TABLE IF NOT EXISTS subject (
    subject_id INT PRIMARY KEY AUTO_INCREMENT,
    subject_name VARCHAR(100) NOT NULL,
    grade_id INT NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (grade_id) REFERENCES grade(grade_id) ON DELETE CASCADE,
    UNIQUE KEY unique_subject_grade (subject_name, grade_id)
);

-- ============================================
-- TEACHER ↔ CLASS / SUBJECT ASSIGNMENT TABLES
-- ============================================

-- Teacher ↔ Class assignment (which grades a teacher is responsible for)
CREATE TABLE IF NOT EXISTS teacher_class (
    id INT PRIMARY KEY AUTO_INCREMENT,
    teacher_NIC VARCHAR(20) NOT NULL,
    grade_id INT NOT NULL,
    is_class_teacher BOOLEAN DEFAULT FALSE,
    academic_year INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_NIC) REFERENCES teacher(NIC) ON DELETE CASCADE,
    FOREIGN KEY (grade_id) REFERENCES grade(grade_id) ON DELETE CASCADE,
    UNIQUE KEY unique_teacher_class (teacher_NIC, grade_id, academic_year)
);

CREATE INDEX idx_teacher_class_nic ON teacher_class(teacher_NIC);
CREATE INDEX idx_teacher_class_grade ON teacher_class(grade_id);

-- Teacher ↔ Subject assignment (which subjects a teacher teaches in a grade)
CREATE TABLE IF NOT EXISTS teacher_subject (
    id INT PRIMARY KEY AUTO_INCREMENT,
    teacher_NIC VARCHAR(20) NOT NULL,
    subject_id INT NOT NULL,
    grade_id INT NOT NULL,
    academic_year INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (teacher_NIC) REFERENCES teacher(NIC) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subject(subject_id) ON DELETE CASCADE,
    FOREIGN KEY (grade_id) REFERENCES grade(grade_id) ON DELETE CASCADE,
    UNIQUE KEY unique_teacher_subject (teacher_NIC, subject_id, grade_id, academic_year)
);

CREATE INDEX idx_teacher_subject_nic ON teacher_subject(teacher_NIC);
CREATE INDEX idx_teacher_subject_subject ON teacher_subject(subject_id);

-- Exam Type Lookup Table
CREATE TABLE IF NOT EXISTS exam_type (
    exam_type_id INT PRIMARY KEY AUTO_INCREMENT,
    exam_type_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default exam types for Central College Anuradhapura
-- Only term tests that go into report cards
INSERT IGNORE INTO exam_type (exam_type_name, description) VALUES 
('1st Term', 'First term examination'),
('2nd Term', 'Second term examination'),
('3rd Term', 'Third term examination');

-- Exam Table
CREATE TABLE IF NOT EXISTS exam (
    exam_id INT PRIMARY KEY AUTO_INCREMENT,
    exam_name VARCHAR(100) NOT NULL,
    exam_type_id INT NOT NULL,
    subject_id INT NOT NULL,
    grade_id INT NOT NULL,
    exam_date DATE NOT NULL,
    max_marks DECIMAL(5, 2) NOT NULL DEFAULT 100.00,
    duration_minutes INT NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (exam_type_id) REFERENCES exam_type(exam_type_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_id) REFERENCES subject(subject_id) ON DELETE CASCADE,
    FOREIGN KEY (grade_id) REFERENCES grade(grade_id) ON DELETE CASCADE
);

-- Result Table
CREATE TABLE IF NOT EXISTS result (
    result_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20) NOT NULL,
    exam_id INT NOT NULL,
    marks_obtained DECIMAL(5, 2) NOT NULL,
    grade_letter VARCHAR(5),
    teacher_NIC VARCHAR(20),
    remarks TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (exam_id) REFERENCES exam(exam_id) ON DELETE CASCADE,
    FOREIGN KEY (teacher_NIC) REFERENCES teacher(NIC) ON DELETE SET NULL,
    UNIQUE KEY unique_result (student_id, exam_id)
);

-- ============================================
-- FEE MANAGEMENT TABLES
-- ============================================

-- Fee Type Lookup Table
CREATE TABLE IF NOT EXISTS fee_type (
    fee_type_id INT PRIMARY KEY AUTO_INCREMENT,
    fee_type_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    default_amount DECIMAL(10, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert Central College Anuradhapura specific fee types
-- Government national school with no tuition fees
INSERT IGNORE INTO fee_type (fee_type_name, description, default_amount) VALUES 
('SDS Contribution', 'School Development Society contribution', 1000.00),
('Society/Club Fee', 'Society and club membership fee', 500.00),
('Trip Charge', 'Educational trip charges', 1500.00),
('Library Fine', 'Library fine for overdue books', 50.00),
('Lost Book Charge', 'Charge for lost library books', 1000.00);

-- Fee Table
CREATE TABLE IF NOT EXISTS fee (
    fee_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20) NOT NULL,
    fee_type_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    due_date DATE NOT NULL,
    paid_date DATE,
    status ENUM('Pending', 'Paid', 'Overdue', 'Cancelled') DEFAULT 'Pending',
    receipt_no VARCHAR(50) UNIQUE,
    payment_method VARCHAR(50) NOT NULL DEFAULT 'Cash',
    remarks TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (fee_type_id) REFERENCES fee_type(fee_type_id) ON DELETE CASCADE
);

-- ============================================

-- EVENTS & NOTICES TABLES
-- ============================================

-- Event Status Lookup Table
CREATE TABLE IF NOT EXISTS event_status (
    event_status_id INT PRIMARY KEY AUTO_INCREMENT,
    status_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default event statuses
INSERT IGNORE INTO event_status (status_name, description) VALUES 
('Active', 'Upcoming event'),
('Completed', 'Event completed'),
('Cancelled', 'Event cancelled'),
('Postponed', 'Event postponed');

-- Event Table
CREATE TABLE IF NOT EXISTS event (
    event_id INT PRIMARY KEY AUTO_INCREMENT,
    event_name VARCHAR(200) NOT NULL,
    description TEXT,
    start_date DATETIME NOT NULL,
    end_date DATETIME,
    event_status_id INT NOT NULL,
    created_by VARCHAR(100),
    location VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (event_status_id) REFERENCES event_status(event_status_id) ON DELETE CASCADE
);

-- ============================================
-- FINANCE TABLES
-- ============================================

-- Transaction Type Lookup Table
CREATE TABLE IF NOT EXISTS transaction_type (
    transaction_type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default transaction types
INSERT IGNORE INTO transaction_type (type_name, description) VALUES 
('Income', 'Income transaction'),
('Expense', 'Expense transaction');

-- Finance Table
CREATE TABLE IF NOT EXISTS finance (
    finance_id INT PRIMARY KEY AUTO_INCREMENT,
    description TEXT NOT NULL,
    amount DECIMAL(12, 2) NOT NULL,
    transaction_type_id INT NOT NULL,
    transaction_date DATE NOT NULL,
    category VARCHAR(100),
    added_by VARCHAR(100),
    reference_no VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (transaction_type_id) REFERENCES transaction_type(transaction_type_id) ON DELETE CASCADE
);

-- ============================================
-- LIBRARY & INVENTORY TABLES
-- ============================================

-- Book Category Lookup Table
CREATE TABLE IF NOT EXISTS book_category (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default book categories
INSERT IGNORE INTO book_category (category_name, description) VALUES 
('Fiction', 'Fiction books'),
('Science', 'Science books'),
('Textbook', 'Textbooks'),
('Reference', 'Reference books'),
('History', 'History books'),
('Biography', 'Biographies'),
('Technology', 'Technology books');

-- Book Table
CREATE TABLE IF NOT EXISTS book (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(100) NOT NULL,
    isbn VARCHAR(20) UNIQUE,
    category_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    available_qty INT NOT NULL DEFAULT 1,
    publisher VARCHAR(100),
    publication_year INT,
    price DECIMAL(10, 2),
    location VARCHAR(50),
    barcode VARCHAR(50) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES book_category(category_id) ON DELETE CASCADE
);

-- Book Issue Table
CREATE TABLE IF NOT EXISTS book_issue (
    issue_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT NOT NULL,
    student_id VARCHAR(20) NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE,
    fine DECIMAL(10, 2) DEFAULT 0.00,
    status ENUM('Issued', 'Returned', 'Overdue') DEFAULT 'Issued',
    remarks TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (book_id) REFERENCES book(book_id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE
);

-- ============================================
-- INDEXES FOR PERFORMANCE
-- ============================================

-- Student indexes
CREATE INDEX idx_student_grade ON student(grade_id);
CREATE INDEX idx_student_guardian ON student(guardian_id);
CREATE INDEX idx_student_active ON student(is_active);

-- Teacher indexes
CREATE INDEX idx_teacher_type ON teacher(teacher_type_id);
CREATE INDEX idx_teacher_status ON teacher(status_id);

-- Exam indexes
CREATE INDEX idx_exam_subject ON exam(subject_id);
CREATE INDEX idx_exam_grade ON exam(grade_id);
CREATE INDEX idx_exam_date ON exam(exam_date);

-- Result indexes
CREATE INDEX idx_result_student ON result(student_id);
CREATE INDEX idx_result_exam ON result(exam_id);

-- Fee indexes
CREATE INDEX idx_fee_student ON fee(student_id);
CREATE INDEX idx_fee_type ON fee(fee_type_id);
CREATE INDEX idx_fee_status ON fee(status);
CREATE INDEX idx_fee_date ON fee(due_date);

-- Attendance indexes
CREATE INDEX idx_student_attendance_student ON student_attendance(student_id);
CREATE INDEX idx_student_attendance_date ON student_attendance(attendance_date);
CREATE INDEX idx_teacher_attendance_teacher ON teacher_attendance(teacher_NIC);
CREATE INDEX idx_teacher_attendance_date ON teacher_attendance(attendance_date);

-- ============================================
-- SAMPLE DATA FOR TESTING
-- ============================================

-- Insert sample admin user (password: admin123)
INSERT IGNORE INTO user (username, password, email, user_type_id) VALUES 
('admin', '$2a$12$MxoUMUOhsaGknIn6rI0c2.jhYvzm67M7x4NA2J1BqxFJzN41TC1I6', 'educore.cca@gmail.com', 1);

-- ============================================
-- SAMPLE GUARDIANS (Sri Lankan)
-- ============================================

INSERT IGNORE INTO guardian (first_name, last_name, nic, relationship, phone, email, address, occupation) VALUES 
('Kumara', 'Bandara', '751234567V', 'Father', '0712345678', 'kumara.bandara@gmail.com', 'No. 45, Main Street, Anuradhapura', 'Teacher'),
('Priyanka', 'Silva', '801234567V', 'Mother', '0723456789', 'priyanka.silva@yahoo.com', 'No. 23, School Road, Anuradhapura', 'Banker'),
('Saman', 'Perera', '781234567V', 'Father', '0734567890', 'saman.perera@hotmail.com', 'No. 67, New Town, Anuradhapura', 'Engineer'),
('Fathima', 'Mohamed', '851234567V', 'Mother', '0745678901', 'fathima.mohamed@gmail.com', 'No. 12, Mosque Road, Anuradhapura', 'Doctor'),
('Nimal', 'Fernando', '771234567V', 'Father', '0756789012', 'nimal.fernando@sltnet.lk', 'No. 89, Hospital Road, Anuradhapura', 'Lawyer'),
('Keshara', 'Jayasinghe', '821234567V', 'Mother', '0767890123', 'keshara.jayasinghe@gmail.com', 'No. 34, College Avenue, Anuradhapura', 'Accountant'),
('Sivanathan', 'Kandasamy', '791234567V', 'Father', '0778901234', 'sivanathan.kandasamy@yahoo.com', 'No. 56, Temple Road, Anuradhapura', 'Businessman'),
('Ruwan', 'Rathnayake', '761234567V', 'Father', '0789012345', 'ruwan.rathnayake@gmail.com', 'No. 78, Lake Drive, Anuradhapura', 'Farmer'),
('Tharushi', 'Dissanayake', '861234567V', 'Mother', '0790123456', 'tharushi.dissanayake@hotmail.com', 'No. 91, Temple Street, Anuradhapura', 'Nurse'),
('Kasun', 'Ariyaratne', '741234567V', 'Father', '0701234567', 'kasun.ariyaratne@sltnet.lk', 'No. 19, Main Road, Anuradhapura', 'Soldier');

-- ============================================
-- SAMPLE STUDENTS (Sri Lankan)
-- ============================================

INSERT IGNORE INTO student (student_id, first_name, last_name, dob, gender, nic, email, phone, address, grade_id, guardian_id, registration_date, is_active) VALUES 
('STU-0001', 'Dilshan', 'Bandara', '2012-05-15', 'Male', '201245678908', 'dilshan.bandara@gmail.com', '0719876543', 'No. 45, Main Street, Anuradhapura', 4, 1, '2024-01-15', TRUE),
('STU-0002', 'Sanduni', 'Silva', '2012-08-22', 'Female', '201234567897', 'sanduni.silva@yahoo.com', '0728765432', 'No. 23, School Road, Anuradhapura', 4, 2, '2024-01-16', TRUE),
('STU-0003', 'Isuru', 'Perera', '2011-03-10', 'Male', '201123456789', 'isuru.perera@hotmail.com', '0737654321', 'No. 67, New Town, Anuradhapura', 5, 3, '2024-01-17', TRUE),
('STU-0004', 'Ayesha', 'Mohamed', '2012-11-05', 'Female', '201298765432', 'ayesha.mohamed@gmail.com', '0746543210', 'No. 12, Mosque Road, Anuradhapura', 4, 4, '2024-01-18', TRUE),
('STU-0005', 'Nipun', 'Fernando', '2011-07-18', 'Male', '201187654321', 'nipun.fernando@sltnet.lk', '0755432109', 'No. 89, Hospital Road, Anuradhapura', 5, 5, '2024-01-19', TRUE),
('STU-0006', 'Rashmi', 'Jayasinghe', '2012-02-28', 'Female', '201276543210', 'rashmi.jayasinghe@gmail.com', '0764321098', 'No. 34, College Avenue, Anuradhapura', 4, 6, '2024-01-20', TRUE),
('STU-0007', 'Vithusan', 'Kandasamy', '2011-09-12', 'Male', '201165432109', 'vithusan.kandasamy@yahoo.com', '0773210987', 'No. 56, Temple Road, Anuradhapura', 5, 7, '2024-01-21', TRUE),
('STU-0008', 'Thisara', 'Rathnayake', '2012-04-30', 'Male', '201254321098', 'thisara.rathnayake@gmail.com', '0782109876', 'No. 78, Lake Drive, Anuradhapura', 4, 8, '2024-01-22', TRUE),
('STU-0009', 'Senuja', 'Dissanayake', '2011-12-08', 'Female', '201143210987', 'senuja.dissanayake@hotmail.com', '0791098765', 'No. 91, Temple Street, Anuradhapura', 5, 9, '2024-01-23', TRUE),
('STU-0010', 'Yasith', 'Ariyaratne', '2012-06-25', 'Male', '201232109876', 'yasith.ariyaratne@sltnet.lk', '0700987654', 'No. 19, Main Road, Anuradhapura', 4, 10, '2024-01-24', TRUE);

-- Create user accounts for students (password: student123)
INSERT IGNORE INTO user (username, password, email, user_type_id) VALUES 
('dilshan.bandara', '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq', 'dilshan.bandara@gmail.com', 3),
('sanduni.silva', '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq', 'sanduni.silva@yahoo.com', 3),
('isuru.perera', '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq', 'isuru.perera@hotmail.com', 3),
('ayesha.mohamed', '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq', 'ayesha.mohamed@gmail.com', 3),
('nipun.fernando', '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq', 'nipun.fernando@sltnet.lk', 3),
('rashmi.jayasinghe', '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq', 'rashmi.jayasinghe@gmail.com', 3),
('vithusan.kandasamy', '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq', 'vithusan.kandasamy@yahoo.com', 3),
('thisara.rathnayake', '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq', 'thisara.rathnayake@gmail.com', 3),
('senuja.dissanayake', '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq', 'senuja.dissanayake@hotmail.com', 3),
('yasith.ariyaratne', '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq', 'yasith.ariyaratne@sltnet.lk', 3);

-- Update student records with user IDs
UPDATE student SET user_id = (SELECT user_id FROM user WHERE username = 'dilshan.bandara') WHERE student_id = 'STU-0001';
UPDATE student SET user_id = (SELECT user_id FROM user WHERE username = 'sanduni.silva') WHERE student_id = 'STU-0002';
UPDATE student SET user_id = (SELECT user_id FROM user WHERE username = 'isuru.perera') WHERE student_id = 'STU-0003';
UPDATE student SET user_id = (SELECT user_id FROM user WHERE username = 'ayesha.mohamed') WHERE student_id = 'STU-0004';
UPDATE student SET user_id = (SELECT user_id FROM user WHERE username = 'nipun.fernando') WHERE student_id = 'STU-0005';
UPDATE student SET user_id = (SELECT user_id FROM user WHERE username = 'rashmi.jayasinghe') WHERE student_id = 'STU-0006';
UPDATE student SET user_id = (SELECT user_id FROM user WHERE username = 'vithusan.kandasamy') WHERE student_id = 'STU-0007';
UPDATE student SET user_id = (SELECT user_id FROM user WHERE username = 'thisara.rathnayake') WHERE student_id = 'STU-0008';
UPDATE student SET user_id = (SELECT user_id FROM user WHERE username = 'senuja.dissanayake') WHERE student_id = 'STU-0009';
UPDATE student SET user_id = (SELECT user_id FROM user WHERE username = 'yasith.ariyaratne') WHERE student_id = 'STU-0010';

-- ============================================
-- SAMPLE TEACHERS (Sri Lankan)
-- ============================================

INSERT IGNORE INTO teacher (NIC, first_name, last_name, dob, gender, email, phone, address, teacher_type_id, username, password, salary, hire_date, status_id) VALUES 
('851234567V', 'Sunil', 'Wijesinghe', '1985-03-15', 'Male', 'sunil.wijesinghe@educore.lk', '0711111111', 'No. 10, Teachers Quarters, Anuradhapura', 1, 'sunil.wijesinghe', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 75000.00, '2020-01-15', 1),
('821234567V', 'Malini', 'Samarasinghe', '1987-07-22', 'Female', 'malini.samarasinghe@educore.lk', '0722222222', 'No. 11, Teachers Quarters, Anuradhapura', 1, 'malini.samarasinghe', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 72000.00, '2019-06-10', 1),
('791234567V', 'Kamal', 'Senaratne', '1984-11-08', 'Male', 'kamal.senaratne@educore.lk', '0733333333', 'No. 12, Teachers Quarters, Anuradhapura', 1, 'kamal.senaratne', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 78000.00, '2018-03-20', 1),
('861234567V', 'Deepika', 'Ranaweera', '1988-05-30', 'Female', 'deepika.ranaweera@educore.lk', '0744444444', 'No. 13, Teachers Quarters, Anuradhapura', 1, 'deepika.ranaweera', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 71000.00, '2021-01-05', 1),
('801234567V', 'Pradeep', 'Jayathilake', '1986-09-12', 'Male', 'pradeep.jayathilake@educore.lk', '0755555555', 'No. 14, Teachers Quarters, Anuradhapura', 1, 'pradeep.jayathilake', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 76000.00, '2019-09-15', 1),
('841234567V', 'Samanthi', 'Perera', '1989-02-18', 'Female', 'samanthi.perera@educore.lk', '0766666666', 'No. 15, Teachers Quarters, Anuradhapura', 1, 'samanthi.perera', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 73000.00, '2020-07-01', 1),
('771234567V', 'Nimal', 'Hettiarachchi', '1983-12-25', 'Male', 'nimal.hettiarachchi@educore.lk', '0777777777', 'No. 16, Teachers Quarters, Anuradhapura', 1, 'nimal.hettiarachchi', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 80000.00, '2017-04-10', 1),
('831234567V', 'Rasika', 'Karunaratne', '1985-08-05', 'Male', 'rasika.karunaratne@educore.lk', '0788888888', 'No. 17, Teachers Quarters, Anuradhapura', 1, 'rasika.karunaratne', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 74000.00, '2019-02-28', 1),
('871234567V', 'Nilushi', 'Silva', '1990-04-14', 'Female', 'nilushi.silva@educore.lk', '0799999999', 'No. 18, Teachers Quarters, Anuradhapura', 1, 'nilushi.silva', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 70000.00, '2022-01-10', 1),
('761234567V', 'Asela', 'Bandara', '1982-10-20', 'Male', 'asela.bandara@educore.lk', '0700000000', 'No. 19, Teachers Quarters, Anuradhapura', 1, 'asela.bandara', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 82000.00, '2016-06-15', 1);

-- Create user accounts for teachers (password: teacher123)
INSERT IGNORE INTO user (username, password, email, user_type_id) VALUES 
('sunil.wijesinghe', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'sunil.wijesinghe@educore.lk', 2),
('malini.samarasinghe', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'malini.samarasinghe@educore.lk', 2),
('kamal.senaratne', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'kamal.senaratne@educore.lk', 2),
('deepika.ranaweera', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'deepika.ranaweera@educore.lk', 2),
('pradeep.jayathilake', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'pradeep.jayathilake@educore.lk', 2),
('samanthi.perera', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'samanthi.perera@educore.lk', 2),
('nimal.hettiarachchi', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'nimal.hettiarachchi@educore.lk', 2),
('rasika.karunaratne', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'rasika.karunaratne@educore.lk', 2),
('nilushi.silva', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'nilushi.silva@educore.lk', 2),
('asela.bandara', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'asela.bandara@educore.lk', 2);

-- Update teacher records with user IDs
UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'sunil.wijesinghe') WHERE NIC = '851234567V';
UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'malini.samarasinghe') WHERE NIC = '821234567V';
UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'kamal.senaratne') WHERE NIC = '791234567V';
UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'deepika.ranaweera') WHERE NIC = '861234567V';
UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'pradeep.jayathilake') WHERE NIC = '801234567V';
UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'samanthi.perera') WHERE NIC = '841234567V';
UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'nimal.hettiarachchi') WHERE NIC = '771234567V';
UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'rasika.karunaratne') WHERE NIC = '831234567V';
UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'nilushi.silva') WHERE NIC = '871234567V';
UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'asela.bandara') WHERE NIC = '761234567V';

-- ============================================
-- SAMPLE SUBJECTS
-- ============================================

-- Grade IDs from the seed above: 4 = Grade 7A, 5 = Grade 7B,
-- 7 = Grade 8A, 10 = Grade 9A. Keep every subject tied to its real grade.
INSERT IGNORE INTO subject (subject_name, grade_id, description) VALUES 
('Mathematics', 4, 'Mathematics for Grade 7A'),
('Science', 4, 'Science for Grade 7A'),
('English', 4, 'English Language for Grade 7A'),
('Sinhala', 4, 'Sinhala Language for Grade 7A'),
('Mathematics', 5, 'Mathematics for Grade 7B'),
('Science', 5, 'Science for Grade 7B'),
('English', 5, 'English Language for Grade 7B'),
('Sinhala', 5, 'Sinhala Language for Grade 7B'),
('Mathematics', 7, 'Mathematics for Grade 8A'),
('Science', 7, 'Science for Grade 8A'),
('English', 7, 'English Language for Grade 8A'),
('Sinhala', 7, 'Sinhala Language for Grade 8A'),
('Mathematics', 10, 'Mathematics for Grade 9A'),
('Science', 10, 'Science for Grade 9A'),
('English', 10, 'English Language for Grade 9A'),
('Sinhala', 10, 'Sinhala Language for Grade 9A');

-- ============================================
-- SAMPLE TEACHER-SUBJECT ASSIGNMENTS
-- ============================================

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '851234567V', subject_id, 4, 2024 FROM subject WHERE subject_name = 'Mathematics' AND grade_id = 4 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '851234567V', subject_id, 7, 2024 FROM subject WHERE subject_name = 'Mathematics' AND grade_id = 7 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '821234567V', subject_id, 4, 2024 FROM subject WHERE subject_name = 'Science' AND grade_id = 4 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '821234567V', subject_id, 7, 2024 FROM subject WHERE subject_name = 'Science' AND grade_id = 7 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '791234567V', subject_id, 4, 2024 FROM subject WHERE subject_name = 'English' AND grade_id = 4 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '791234567V', subject_id, 7, 2024 FROM subject WHERE subject_name = 'English' AND grade_id = 7 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '861234567V', subject_id, 4, 2024 FROM subject WHERE subject_name = 'Sinhala' AND grade_id = 4 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '861234567V', subject_id, 7, 2024 FROM subject WHERE subject_name = 'Sinhala' AND grade_id = 7 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '801234567V', subject_id, 10, 2024 FROM subject WHERE subject_name = 'Mathematics' AND grade_id = 10 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '801234567V', subject_id, 10, 2024 FROM subject WHERE subject_name = 'Science' AND grade_id = 10 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '841234567V', subject_id, 10, 2024 FROM subject WHERE subject_name = 'English' AND grade_id = 10 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '841234567V', subject_id, 10, 2024 FROM subject WHERE subject_name = 'Sinhala' AND grade_id = 10 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '771234567V', subject_id, 4, 2024 FROM subject WHERE subject_name = 'Sinhala' AND grade_id = 4 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '771234567V', subject_id, 5, 2024 FROM subject WHERE subject_name = 'Mathematics' AND grade_id = 5 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '831234567V', subject_id, 5, 2024 FROM subject WHERE subject_name = 'English' AND grade_id = 5 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '831234567V', subject_id, 7, 2024 FROM subject WHERE subject_name = 'Sinhala' AND grade_id = 7 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '871234567V', subject_id, 10, 2024 FROM subject WHERE subject_name = 'Mathematics' AND grade_id = 10 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '871234567V', subject_id, 10, 2024 FROM subject WHERE subject_name = 'English' AND grade_id = 10 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '761234567V', subject_id, 10, 2024 FROM subject WHERE subject_name = 'Science' AND grade_id = 10 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year) 
SELECT '761234567V', subject_id, 10, 2024 FROM subject WHERE subject_name = 'Sinhala' AND grade_id = 10 LIMIT 1;

-- ============================================
-- SAMPLE TEACHER-CLASS ASSIGNMENTS
-- ============================================

INSERT IGNORE INTO teacher_class (teacher_NIC, grade_id, is_class_teacher, academic_year) VALUES 
('851234567V', 4, TRUE, 2024),
('821234567V', 7, TRUE, 2024),
('791234567V', 10, TRUE, 2024),
('861234567V', 4, FALSE, 2024),
('801234567V', 5, FALSE, 2024),
('841234567V', 10, FALSE, 2024),
('771234567V', 5, FALSE, 2024),
('831234567V', 7, FALSE, 2024),
('871234567V', 10, FALSE, 2024),
('761234567V', 4, FALSE, 2024);

-- ============================================
-- SAMPLE EXAMS
-- ============================================

INSERT IGNORE INTO exam (exam_name, exam_type_id, subject_id, grade_id, exam_date, max_marks, duration_minutes, description) 
SELECT 'Mathematics 1st Term', 1, subject_id, 4, '2024-03-15', 100, 120, 'First term mathematics examination' 
FROM subject WHERE subject_name = 'Mathematics' AND grade_id = 4 LIMIT 1;

INSERT IGNORE INTO exam (exam_name, exam_type_id, subject_id, grade_id, exam_date, max_marks, duration_minutes, description) 
SELECT 'Science 1st Term', 1, subject_id, 4, '2024-03-18', 100, 90, 'First term science examination' 
FROM subject WHERE subject_name = 'Science' AND grade_id = 4 LIMIT 1;

INSERT IGNORE INTO exam (exam_name, exam_type_id, subject_id, grade_id, exam_date, max_marks, duration_minutes, description) 
SELECT 'English 1st Term', 1, subject_id, 4, '2024-03-20', 100, 90, 'First term English examination' 
FROM subject WHERE subject_name = 'English' AND grade_id = 4 LIMIT 1;

INSERT IGNORE INTO exam (exam_name, exam_type_id, subject_id, grade_id, exam_date, max_marks, duration_minutes, description) 
SELECT 'Sinhala 1st Term', 1, subject_id, 4, '2024-03-22', 100, 90, 'First term Sinhala examination' 
FROM subject WHERE subject_name = 'Sinhala' AND grade_id = 4 LIMIT 1;

INSERT IGNORE INTO exam (exam_name, exam_type_id, subject_id, grade_id, exam_date, max_marks, duration_minutes, description) 
SELECT 'Mathematics 1st Term', 1, subject_id, 7, '2024-03-16', 100, 120, 'First term mathematics examination' 
FROM subject WHERE subject_name = 'Mathematics' AND grade_id = 7 LIMIT 1;

INSERT IGNORE INTO exam (exam_name, exam_type_id, subject_id, grade_id, exam_date, max_marks, duration_minutes, description) 
SELECT 'Science 1st Term', 1, subject_id, 7, '2024-03-19', 100, 90, 'First term science examination' 
FROM subject WHERE subject_name = 'Science' AND grade_id = 7 LIMIT 1;

-- ============================================
-- SAMPLE FEES
-- ============================================

INSERT IGNORE INTO fee (student_id, fee_type_id, amount, due_date, status) VALUES 
('STU-0001', 1, 1000.00, '2024-02-01', 'Overdue'),
('STU-0001', 2, 500.00, '2024-02-01', 'Overdue'),
('STU-0002', 1, 1000.00, '2024-02-01', 'Overdue'),
('STU-0002', 2, 500.00, '2024-02-01', 'Overdue'),
('STU-0003', 1, 1000.00, '2024-02-01', 'Overdue'),
('STU-0003', 2, 500.00, '2024-02-01', 'Overdue'),
('STU-0004', 1, 1000.00, '2024-02-01', 'Overdue'),
('STU-0004', 2, 500.00, '2024-02-01', 'Overdue'),
('STU-0005', 1, 1000.00, '2024-02-01', 'Overdue'),
('STU-0005', 2, 500.00, '2024-02-01', 'Overdue');

-- Insert sample teacher login and teacher. The NIC must not collide with Pradeep Jayathilake.
INSERT IGNORE INTO user (username, password, email, user_type_id) VALUES
('teacher1', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 'sarah.smith@educore.com', 2);

INSERT IGNORE INTO teacher (NIC, first_name, last_name, dob, gender, email, phone, address, teacher_type_id, username, password, salary, hire_date, status_id) VALUES 
('902345678V', 'Dr. Sarah', 'Smith', '1985-03-20', 'Female', 'sarah.smith@educore.com', '0771234569', '456 School Road, Anuradhapura', 1, 'teacher1', '$2a$12$yTYtlecH1RC1ZQRbTkhg7ufKsDoLxZdWxI1Rqydyce97sXUMbnGZO', 75000.00, '2020-01-15', 1);

UPDATE teacher SET user_id = (SELECT user_id FROM user WHERE username = 'teacher1') WHERE NIC = '902345678V';

-- Insert Grade 6 subjects. The composite (subject_name, grade_id) key allows
-- the same subject name to exist in multiple grades.
INSERT IGNORE INTO subject (subject_name, grade_id, description) VALUES 
('Mathematics', 1, 'Mathematics for Grade 6A'),
('Science', 1, 'Science for Grade 6A'),
('English', 1, 'English Language for Grade 6A'),
('Mathematics', 2, 'Mathematics for Grade 6B'),
('Science', 2, 'Science for Grade 6B'),
('English', 2, 'English Language for Grade 6B'),
('Mathematics', 3, 'Mathematics for Grade 6C'),
('Science', 3, 'Science for Grade 6C'),
('English', 3, 'English Language for Grade 6C');

-- Assign sample teacher to Grade 6A (class teacher) and Grade 6B
INSERT IGNORE INTO teacher_class (teacher_NIC, grade_id, is_class_teacher, academic_year) VALUES 
('902345678V', 1, TRUE, YEAR(CURDATE())),
('902345678V', 2, FALSE, YEAR(CURDATE()));

-- Assign sample teacher to teach Mathematics and Science in Grade 6A
INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year)
SELECT '902345678V', subject_id, 1, YEAR(CURDATE()) FROM subject
WHERE subject_name = 'Mathematics' AND grade_id = 1 LIMIT 1;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year)
SELECT '902345678V', subject_id, 1, YEAR(CURDATE()) FROM subject
WHERE subject_name = 'Science' AND grade_id = 1 LIMIT 1;

-- Insert sample exam using the real Grade 6A Mathematics subject ID
INSERT IGNORE INTO exam (exam_name, exam_type_id, subject_id, grade_id, exam_date, max_marks, duration_minutes, description)
SELECT 'Term Test 1 - Mathematics', 1, subject_id, 1, CURDATE() + INTERVAL 7 DAY, 100.00, 90, 'First term test for Mathematics'
FROM subject WHERE subject_name = 'Mathematics' AND grade_id = 1 LIMIT 1;

-- Insert sample fee (using SDS Contribution - fee_type_id = 1)
INSERT IGNORE INTO fee (student_id, fee_type_id, amount, due_date, status) VALUES 
('STU-0010', 1, 1000.00, CURDATE() + INTERVAL 30 DAY, 'Pending');

-- Insert sample books
INSERT IGNORE INTO book (title, author, isbn, category_id, quantity, available_qty, publisher, publication_year, price, location, barcode) VALUES 
('Introduction to Java Programming', 'Daniel Liang', '978-0134694024', 3, 10, 8, 'Pearson', 2017, 1500.00, 'A-12', 'BK001'),
('Data Structures and Algorithms', 'Mark Allen Weiss', '978-0132846373', 3, 8, 6, 'Pearson', 2016, 1800.00, 'A-13', 'BK002'),
('Advanced Mathematics', 'James Stewart', '978-1305271780', 2, 12, 10, 'Cengage Learning', 2015, 2200.00, 'B-01', 'BK003'),
('Physics for Scientists', 'Raymond Serway', '978-1305112448', 2, 15, 12, 'Cengage Learning', 2018, 2500.00, 'B-02', 'BK004'),
('World History', 'William Duiker', '978-1305089108', 5, 6, 5, 'Cengage Learning', 2015, 1200.00, 'C-01', 'BK005'),
('Steve Jobs Biography', 'Walter Isaacson', '978-1451648539', 1, 5, 4, 'Simon & Schuster', 2011, 800.00, 'C-02', 'BK006'),
('Clean Code', 'Robert Martin', '978-0132350884', 6, 8, 7, 'Prentice Hall', 2008, 1700.00, 'A-14', 'BK007'),
('The Pragmatic Programmer', 'Andrew Hunt', '978-0201616224', 6, 7, 6, 'Addison-Wesley', 1999, 1600.00, 'A-15', 'BK008');

-- ============================================
-- COMPREHENSIVE DEMO DATA
-- Every grade/section has students, subjects, exams, marks,
-- attendance, fees and library activity.
-- These statements are also safe to run on an existing demo database.
-- ============================================

-- Three additional students for every grade/section. Existing students are
-- kept, so Grade 7A/7B simply have more than three students.
DROP TEMPORARY TABLE IF EXISTS demo_students;
CREATE TEMPORARY TABLE demo_students AS
SELECT
    g.grade_id,
    n.seq,
    CONCAT('STU-', LPAD(1000 + (g.grade_id - 1) * 3 + n.seq, 4, '0')) AS student_id,
    ELT(1 + MOD(g.grade_id + n.seq, 10),
        'Nimal', 'Kamal', 'Saman', 'Ruwan', 'Dinesh',
        'Kasun', 'Tharindu', 'Chamara', 'Isuru', 'Lahiru') AS first_name,
    ELT(1 + MOD(g.grade_id * 2 + n.seq, 10),
        'Perera', 'Silva', 'Fernando', 'Bandara', 'Jayasinghe',
        'Wickramasinghe', 'Herath', 'Gunawardena', 'Dissanayake', 'Rathnayake') AS last_name,
    CASE WHEN MOD(g.grade_id + n.seq, 2) = 0 THEN 'Female' ELSE 'Male' END AS gender,
    DATE_SUB(CURDATE(), INTERVAL (12 + (g.grade_id DIV 3)) YEAR) AS dob,
    CONCAT('20', LPAD(g.grade_id * 100 + n.seq, 10, '0')) AS nic,
    CONCAT('student', LPAD(g.grade_id, 2, '0'), LPAD(n.seq, 2, '0')) AS username,
    CONCAT('student', LPAD(g.grade_id, 2, '0'), LPAD(n.seq, 2, '0'), '@educore.lk') AS email,
    CONCAT('076', LPAD(g.grade_id * 10 + n.seq, 7, '0')) AS phone,
    CONCAT('No. ', g.grade_id * 10 + n.seq, ', Demo Road, Anuradhapura') AS address,
    CONCAT('75', LPAD(g.grade_id * 100 + n.seq, 8, '0'), 'V') AS guardian_nic,
    CONCAT('guardian', LPAD(g.grade_id, 2, '0'), LPAD(n.seq, 2, '0'), '@educore.lk') AS guardian_email,
    CONCAT('077', LPAD(g.grade_id * 10 + n.seq, 7, '0')) AS guardian_phone
FROM grade g
CROSS JOIN (
    SELECT 1 AS seq UNION ALL SELECT 2 UNION ALL SELECT 3
) n;

INSERT INTO guardian (first_name, last_name, nic, relationship, phone, email, address, occupation)
SELECT CONCAT('Parent', LPAD(d.grade_id, 2, '0'), LPAD(d.seq, 2, '0')),
       d.last_name, d.guardian_nic,
       CASE WHEN d.gender = 'Female' THEN 'Mother' ELSE 'Father' END,
       d.guardian_phone, d.guardian_email, d.address, 'Demo Parent'
FROM demo_students d
WHERE NOT EXISTS (SELECT 1 FROM guardian gd WHERE gd.nic = d.guardian_nic);

INSERT INTO user (username, password, email, user_type_id)
SELECT d.username,
       '$2a$12$LkS6kosTT.4/3lEVrUkIMuw4/4b4/rjzVyEEpzSNGpp6srmIFNbXq',
       d.email, 3
FROM demo_students d
WHERE NOT EXISTS (SELECT 1 FROM user u WHERE u.username = d.username OR u.email = d.email);

INSERT INTO student (student_id, first_name, last_name, dob, gender, nic, email, phone,
                     address, grade_id, guardian_id, user_id, registration_date, is_active)
SELECT d.student_id, d.first_name, d.last_name, d.dob, d.gender, d.nic, d.email,
       d.phone, d.address, d.grade_id, gd.guardian_id, u.user_id, CURDATE(), TRUE
FROM demo_students d
JOIN guardian gd ON gd.nic = d.guardian_nic
JOIN user u ON u.username = d.username
WHERE NOT EXISTS (
    SELECT 1 FROM student s
    WHERE s.student_id = d.student_id OR s.email = d.email OR s.nic = d.nic
);

-- Four core subjects for every grade/section.
INSERT IGNORE INTO subject (subject_name, grade_id, description)
SELECT subj.subject_name, g.grade_id,
       CONCAT(subj.subject_name, ' for ', g.grade_name, ' ', g.section)
FROM grade g
CROSS JOIN (
    SELECT 'Mathematics' AS subject_name UNION ALL
    SELECT 'Science' UNION ALL
    SELECT 'English' UNION ALL
    SELECT 'Sinhala'
) subj;

-- Give every grade a class teacher and a teacher for each subject. Teachers
-- are assigned round-robin so every seeded teacher account has data.
DROP TEMPORARY TABLE IF EXISTS demo_grade_teacher;
CREATE TEMPORARY TABLE demo_grade_teacher AS
SELECT gr.grade_id, t.NIC AS teacher_NIC
FROM (
    SELECT grade_id, ROW_NUMBER() OVER (ORDER BY grade_id) AS rn
    FROM grade
) gr
JOIN (
    SELECT NIC,
           ROW_NUMBER() OVER (ORDER BY (NIC = '902345678V') DESC, NIC) AS rn,
           COUNT(*) OVER () AS teacher_count
    FROM teacher
    WHERE status_id = (SELECT status_id FROM teacher_status WHERE status_name = 'Active')
) t ON t.rn = 1 + MOD(gr.rn - 1, t.teacher_count);

INSERT IGNORE INTO teacher_class (teacher_NIC, grade_id, is_class_teacher, academic_year)
SELECT teacher_NIC, grade_id, TRUE, YEAR(CURDATE())
FROM demo_grade_teacher;

INSERT IGNORE INTO teacher_subject (teacher_NIC, subject_id, grade_id, academic_year)
SELECT dt.teacher_NIC, s.subject_id, s.grade_id, YEAR(CURDATE())
FROM demo_grade_teacher dt
JOIN subject s ON s.grade_id = dt.grade_id;

-- Two exams for every subject and grade: a past 1st-term exam and an
-- upcoming 2nd-term exam.
INSERT INTO exam (exam_name, exam_type_id, subject_id, grade_id, exam_date,
                  max_marks, duration_minutes, description)
SELECT CONCAT('Demo ', s.subject_name, ' ', et.exam_type_name, ' - ',
              g.grade_name, ' ', g.section),
       et.exam_type_id, s.subject_id, s.grade_id,
       DATE_ADD(CURDATE(), INTERVAL (
           CASE et.exam_type_name WHEN '1st Term' THEN -60 ELSE 14 END
           + MOD(s.grade_id, 5)
       ) DAY),
       100.00, 90,
       CONCAT('Auto-generated demo exam: ', s.subject_name, ' ', et.exam_type_name,
              ' for ', g.grade_name, ' ', g.section)
FROM subject s
JOIN grade g ON s.grade_id = g.grade_id
JOIN exam_type et ON et.exam_type_name IN ('1st Term', '2nd Term')
WHERE NOT EXISTS (
    SELECT 1 FROM exam e
    WHERE e.exam_name = CONCAT('Demo ', s.subject_name, ' ', et.exam_type_name,
                               ' - ', g.grade_name, ' ', g.section)
);

-- Marks for every exam and every active student in the matching grade. This
-- also fills the original sample exams that previously had no results.
INSERT IGNORE INTO result (student_id, exam_id, marks_obtained, grade_letter,
                           teacher_NIC, remarks)
SELECT x.student_id, x.exam_id, x.marks_obtained,
       CASE
           WHEN x.marks_obtained >= 75 THEN 'A'
           WHEN x.marks_obtained >= 65 THEN 'B'
           WHEN x.marks_obtained >= 55 THEN 'C'
           WHEN x.marks_obtained >= 35 THEN 'S'
           ELSE 'F'
       END,
       x.teacher_NIC,
       'Auto-generated demo result'
FROM (
    SELECT st.student_id, e.exam_id,
           55 + MOD(CAST(RIGHT(st.student_id, 3) AS UNSIGNED) + e.exam_id * 7, 41) AS marks_obtained,
           (SELECT tc.teacher_NIC
            FROM teacher_class tc
            WHERE tc.grade_id = e.grade_id
            ORDER BY tc.is_class_teacher DESC, tc.teacher_NIC
            LIMIT 1) AS teacher_NIC
    FROM exam e
    JOIN student st ON st.grade_id = e.grade_id AND st.is_active = TRUE
    WHERE NOT EXISTS (
        SELECT 1 FROM result r
        WHERE r.student_id = st.student_id AND r.exam_id = e.exam_id
    )
) x;

-- Attendance for the last 30 days (weekdays only), including today when the
-- script is run on a weekday.
INSERT IGNORE INTO student_attendance (student_id, date_time, attendance_date,
                                       status, check_in_time, check_out_time, remarks)
SELECT st.student_id,
       TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL n.seq DAY), '08:00:00'),
       DATE_SUB(CURDATE(), INTERVAL n.seq DAY),
       CASE
           WHEN MOD(CAST(RIGHT(st.student_id, 3) AS UNSIGNED) + n.seq, 12) = 0 THEN 'Absent'
           WHEN MOD(CAST(RIGHT(st.student_id, 3) AS UNSIGNED) + n.seq, 12) IN (4, 8) THEN 'Late'
           ELSE 'Present'
       END,
       CASE
           WHEN MOD(CAST(RIGHT(st.student_id, 3) AS UNSIGNED) + n.seq, 12) = 0 THEN NULL
           ELSE '08:00:00'
       END,
       CASE
           WHEN MOD(CAST(RIGHT(st.student_id, 3) AS UNSIGNED) + n.seq, 12) = 0 THEN NULL
           ELSE '14:00:00'
       END,
       'Auto-generated demo attendance'
FROM student st
CROSS JOIN (
    SELECT 0 AS seq UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
    UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
    UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11
    UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL SELECT 15
    UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL SELECT 18 UNION ALL SELECT 19
    UNION ALL SELECT 20 UNION ALL SELECT 21 UNION ALL SELECT 22 UNION ALL SELECT 23
    UNION ALL SELECT 24 UNION ALL SELECT 25 UNION ALL SELECT 26 UNION ALL SELECT 27
    UNION ALL SELECT 28 UNION ALL SELECT 29
) n
WHERE st.is_active = TRUE
  AND DAYOFWEEK(DATE_SUB(CURDATE(), INTERVAL n.seq DAY)) BETWEEN 2 AND 6
  AND NOT EXISTS (
      SELECT 1 FROM student_attendance a
      WHERE a.student_id = st.student_id
        AND a.attendance_date = DATE_SUB(CURDATE(), INTERVAL n.seq DAY)
  );

-- Three fee records per student: one paid, one pending and one overdue.
INSERT INTO fee (student_id, fee_type_id, amount, due_date, paid_date, status,
                 receipt_no, payment_method, remarks)
SELECT st.student_id, ft.fee_type_id, ft.default_amount,
       CASE f.seq
           WHEN 1 THEN DATE_SUB(CURDATE(), INTERVAL 45 DAY)
           WHEN 2 THEN DATE_ADD(CURDATE(), INTERVAL 20 DAY)
           ELSE DATE_SUB(CURDATE(), INTERVAL 10 DAY)
       END,
       CASE f.seq WHEN 1 THEN DATE_SUB(CURDATE(), INTERVAL 40 DAY) ELSE NULL END,
       CASE f.seq WHEN 1 THEN 'Paid' WHEN 2 THEN 'Pending' ELSE 'Overdue' END,
       CASE f.seq WHEN 1 THEN CONCAT('RCP-DEMO-', st.student_id, '-1') ELSE NULL END,
       CASE f.seq WHEN 1 THEN 'Cash' WHEN 2 THEN 'Card' ELSE 'Online' END,
       CONCAT('Auto-generated demo fee ', f.seq)
FROM student st
CROSS JOIN (
    SELECT 1 AS seq UNION ALL SELECT 2 UNION ALL SELECT 3
) f
JOIN fee_type ft ON ft.fee_type_name = CASE f.seq
    WHEN 1 THEN 'SDS Contribution'
    WHEN 2 THEN 'Society/Club Fee'
    ELSE 'Trip Charge'
END
WHERE NOT EXISTS (
    SELECT 1 FROM fee x
    WHERE x.student_id = st.student_id
      AND x.remarks = CONCAT('Auto-generated demo fee ', f.seq)
);

-- Finance transactions for both income and expense charts/tables.
INSERT INTO finance (description, amount, transaction_type_id, transaction_date,
                     category, added_by, reference_no)
SELECT x.description, x.amount, tt.transaction_type_id,
       DATE_SUB(CURDATE(), INTERVAL (x.days_ago) DAY),
       x.category, 'admin', x.reference_no
FROM (
    SELECT 'Term fee collection' AS description, 125000.00 AS amount, 'Income' AS type_name, 5 AS days_ago, 'Fees' AS category, 'FIN-DEMO-001' AS reference_no
    UNION ALL SELECT 'SDS contribution collection', 85000.00, 'Income', 12, 'Fees', 'FIN-DEMO-002'
    UNION ALL SELECT 'Library fine collection', 12500.00, 'Income', 20, 'Library', 'FIN-DEMO-003'
    UNION ALL SELECT 'Canteen income', 45000.00, 'Income', 28, 'Canteen', 'FIN-DEMO-004'
    UNION ALL SELECT 'Donation from old students', 100000.00, 'Income', 45, 'Donations', 'FIN-DEMO-005'
    UNION ALL SELECT 'Sports meet sponsorship', 75000.00, 'Income', 60, 'Sponsorship', 'FIN-DEMO-006'
    UNION ALL SELECT 'Teacher salaries', 425000.00, 'Expense', 3, 'Salaries', 'FIN-DEMO-007'
    UNION ALL SELECT 'Electricity bill', 38000.00, 'Expense', 10, 'Utilities', 'FIN-DEMO-008'
    UNION ALL SELECT 'Water bill', 14500.00, 'Expense', 16, 'Utilities', 'FIN-DEMO-009'
    UNION ALL SELECT 'Classroom repairs', 56000.00, 'Expense', 25, 'Maintenance', 'FIN-DEMO-010'
    UNION ALL SELECT 'Library books purchase', 72000.00, 'Expense', 40, 'Library', 'FIN-DEMO-011'
    UNION ALL SELECT 'Sports equipment', 32500.00, 'Expense', 55, 'Sports', 'FIN-DEMO-012'
) x
JOIN transaction_type tt ON tt.type_name = x.type_name
WHERE NOT EXISTS (SELECT 1 FROM finance f WHERE f.reference_no = x.reference_no);

-- Events covering every event status.
INSERT INTO event (event_name, description, start_date, end_date, event_status_id,
                   created_by, location)
SELECT x.event_name, x.description, x.start_date, x.end_date,
       es.event_status_id, 'admin', x.location
FROM (
    SELECT 'Annual Sports Meet' AS event_name, 'Inter-house athletics competition' AS description,
           DATE_ADD(CURDATE(), INTERVAL 30 DAY) AS start_date,
           DATE_ADD(CURDATE(), INTERVAL 31 DAY) AS end_date,
           'Active' AS status_name, 'Main Ground' AS location
    UNION ALL SELECT 'Science Exhibition', 'Student science projects and demonstrations',
           DATE_ADD(CURDATE(), INTERVAL 45 DAY), DATE_ADD(CURDATE(), INTERVAL 45 DAY),
           'Active', 'Main Hall'
    UNION ALL SELECT 'Parents Meeting', 'Term progress meeting with parents',
           DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_SUB(CURDATE(), INTERVAL 20 DAY),
           'Completed', 'Auditorium'
    UNION ALL SELECT 'Founders Day', 'School founders day ceremony',
           DATE_SUB(CURDATE(), INTERVAL 60 DAY), DATE_SUB(CURDATE(), INTERVAL 60 DAY),
           'Completed', 'Main Hall'
    UNION ALL SELECT 'Educational Trip', 'Grade 10 educational tour',
           DATE_ADD(CURDATE(), INTERVAL 60 DAY), DATE_ADD(CURDATE(), INTERVAL 61 DAY),
           'Postponed', 'Kandy'
    UNION ALL SELECT 'Inter-School Debate', 'Debate competition with neighbouring schools',
           DATE_ADD(CURDATE(), INTERVAL 21 DAY), DATE_ADD(CURDATE(), INTERVAL 21 DAY),
           'Cancelled', 'Auditorium'
) x
JOIN event_status es ON es.status_name = x.status_name
WHERE NOT EXISTS (SELECT 1 FROM event e WHERE e.event_name = x.event_name);

-- Teacher attendance for the last two weeks (weekdays only).
INSERT IGNORE INTO teacher_attendance (teacher_NIC, date_time, attendance_date,
                                       check_in, check_out, duration)
SELECT t.NIC,
       TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL n.seq DAY), '07:30:00'),
       DATE_SUB(CURDATE(), INTERVAL n.seq DAY),
       '07:30:00', '15:30:00', 480
FROM teacher t
CROSS JOIN (
    SELECT 1 AS seq UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
    UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12
    UNION ALL SELECT 13 UNION ALL SELECT 14
) n
WHERE DAYOFWEEK(DATE_SUB(CURDATE(), INTERVAL n.seq DAY)) BETWEEN 2 AND 6
  AND NOT EXISTS (
      SELECT 1 FROM teacher_attendance a
      WHERE a.teacher_NIC = t.NIC
        AND a.attendance_date = DATE_SUB(CURDATE(), INTERVAL n.seq DAY)
  );

-- Leave requests for every teacher, in both pending and approved states.
INSERT INTO teacher_leave (teacher_NIC, leave_type_id, start_date, end_date,
                           reason, status, approved_by, approved_date)
SELECT t.NIC, lt.leave_type_id,
       DATE_ADD(CURDATE(), INTERVAL (7 + x.seq * 3) DAY),
       DATE_ADD(CURDATE(), INTERVAL (8 + x.seq * 3) DAY),
       CONCAT('Auto-generated demo leave ', x.seq),
       CASE x.seq WHEN 1 THEN 'Approved' ELSE 'Pending' END,
       CASE x.seq WHEN 1 THEN 'admin' ELSE NULL END,
       CASE x.seq WHEN 1 THEN NOW() ELSE NULL END
FROM teacher t
CROSS JOIN (
    SELECT 1 AS seq UNION ALL SELECT 2
) x
JOIN leave_type lt ON lt.leave_type_name = CASE x.seq
    WHEN 1 THEN 'Casual Leave'
    ELSE 'Sick Leave'
END
WHERE NOT EXISTS (
    SELECT 1 FROM teacher_leave tl
    WHERE tl.teacher_NIC = t.NIC
      AND tl.reason = CONCAT('Auto-generated demo leave ', x.seq)
);

-- Extra books so every library category has stock.
INSERT INTO book (title, author, isbn, category_id, quantity, available_qty,
                  publisher, publication_year, price, location, barcode)
SELECT x.title, x.author, x.isbn, x.category_id, 50, 50,
       x.publisher, x.publication_year, x.price, x.location, x.barcode
FROM (
    SELECT 'Oxford School Dictionary' AS title, 'Oxford University Press' AS author,
           '978-0192763502' AS isbn, 4 AS category_id, 'Oxford University Press' AS publisher,
           2019 AS publication_year, 2500.00 AS price, 'D-01' AS location, 'BK009' AS barcode
    UNION ALL SELECT 'Collins World Atlas', 'Collins', '978-0008274395', 4,
           'HarperCollins', 2020, 3200.00, 'D-02', 'BK010'
    UNION ALL SELECT 'The Story of Sri Lanka', 'K. M. de Silva', '978-9550000001', 5,
           'Sri Lanka Press', 2018, 1800.00, 'C-03', 'BK011'
    UNION ALL SELECT 'Python Programming for Beginners', 'Mark Myers', '978-1718500001', 7,
           'No Starch Press', 2021, 2100.00, 'A-16', 'BK012'
) x
WHERE NOT EXISTS (
    SELECT 1 FROM book b WHERE b.barcode = x.barcode OR b.isbn = x.isbn
);

UPDATE book SET quantity = GREATEST(quantity, 50);

-- Remove only auto-generated demo issues so this block stays repeatable.
DELETE FROM book_issue WHERE remarks LIKE 'Auto-generated demo issue%';

-- Every student has at least one active library loan.
INSERT INTO book_issue (book_id, student_id, issue_date, due_date, return_date,
                        fine, status, remarks)
SELECT b.book_id, st.student_id,
       DATE_SUB(CURDATE(), INTERVAL 20 DAY),
       CASE
           WHEN MOD(CAST(RIGHT(st.student_id, 3) AS UNSIGNED) + st.grade_id, 4) = 0
               THEN DATE_SUB(CURDATE(), INTERVAL 5 DAY)
           ELSE DATE_ADD(CURDATE(), INTERVAL 7 DAY)
       END,
       NULL,
       0.00,
       CASE
           WHEN MOD(CAST(RIGHT(st.student_id, 3) AS UNSIGNED) + st.grade_id, 4) = 0 THEN 'Overdue'
           ELSE 'Issued'
       END,
       'Auto-generated demo issue active'
FROM student st
JOIN (
    SELECT book_id, ROW_NUMBER() OVER (ORDER BY book_id) AS rn,
           COUNT(*) OVER () AS book_count
    FROM book
) b ON b.rn = 1 + MOD(CAST(RIGHT(st.student_id, 3) AS UNSIGNED) + st.grade_id, b.book_count)
WHERE NOT EXISTS (
    SELECT 1 FROM book_issue bi
    WHERE bi.student_id = st.student_id
      AND bi.status IN ('Issued', 'Overdue')
);

-- Some students also have returned history and a library fine.
INSERT INTO book_issue (book_id, student_id, issue_date, due_date, return_date,
                        fine, status, remarks)
SELECT b.book_id, st.student_id,
       DATE_SUB(CURDATE(), INTERVAL 45 DAY),
       DATE_SUB(CURDATE(), INTERVAL 20 DAY),
       DATE_SUB(CURDATE(), INTERVAL 25 DAY),
       50.00,
       'Returned',
       'Auto-generated demo issue returned'
FROM student st
JOIN (
    SELECT book_id, ROW_NUMBER() OVER (ORDER BY book_id) AS rn,
           COUNT(*) OVER () AS book_count
    FROM book
) b ON b.rn = 1 + MOD(CAST(RIGHT(st.student_id, 3) AS UNSIGNED) + st.grade_id, b.book_count)
WHERE MOD(CAST(RIGHT(st.student_id, 3) AS UNSIGNED) + st.grade_id, 3) = 0
  AND NOT EXISTS (
      SELECT 1 FROM book_issue bi
      WHERE bi.student_id = st.student_id
        AND bi.remarks = 'Auto-generated demo issue returned'
  );

-- Keep stock counts consistent with the generated issue records.
UPDATE book b
SET b.available_qty = GREATEST(0, b.quantity - (
    SELECT COUNT(*) FROM book_issue bi
    WHERE bi.book_id = b.book_id AND bi.status IN ('Issued', 'Overdue')
));

DROP TEMPORARY TABLE IF EXISTS demo_students;
DROP TEMPORARY TABLE IF EXISTS demo_grade_teacher;

-- ============================================
-- END OF DATABASE SCHEMA
-- ============================================