# EduCore School Management System - Project Documentation

## Project Overview
EduCore is a comprehensive School Management System built with Java Swing, designed to manage all aspects of school administration including student management, teacher management, fees, exams, transport, finance, library, events, and guardians.

## Screenshots

### Sign In
![Sign In](docs/screenshots/sign-in.png)

### Admin Dashboard
![Dashboard](docs/screenshots/dashboard.png)

| Students | Teachers |
| --- | --- |
| ![Students](docs/screenshots/students.png) | ![Teachers](docs/screenshots/teachers.png) |

| Fees | Exams |
| --- | --- |
| ![Fees](docs/screenshots/fees.png) | ![Exams](docs/screenshots/exams.png) |

| Academic Performance | Finance |
| --- | --- |
| ![Academic](docs/screenshots/academic.png) | ![Finance](docs/screenshots/finance.png) |

| Events | Guardians |
| --- | --- |
| ![Events](docs/screenshots/events.png) | ![Guardians](docs/screenshots/guardians.png) |

### Library
![Library](docs/screenshots/library.png)

> All screenshots were captured from the running application using the sample data from `school_management_db.sql`.

## Project Structure

### Package Structure
```
lk.educore.schoolms
├── charts/           # Chart components (PieChart, CurveLineChart)
├── component/        # Custom UI components (RoundPanel)
├── email/            # Email services (SendEmail, SendFileEmail, SendQREmail)
├── exceptions/       # Custom exceptions (DatabaseException, EmailException, ValidationException, BusinessException)
├── gui/              # GUI screens (48+ screens)
├── model/            # Domain and data models (Student, Teacher, Book, BookIssue, FeeRecord, ExamResult, MySQL, etc.)
├── resources/        # Image resources (icons, logos)
├── service/          # Business logic services (AcademicService, LibraryService, FeeService, AttendanceService)
├── theme/            # Look and feel themes (FlatMacLightLaf.properties)
└── validate/         # Validation utilities (DataValidator, JOptionIcon)
```

## Database Configuration

### Database Schema
- File: `school_management_db.sql`
- Tables: 25+ tables in 3NF
- Key tables: user, student, teacher, exam, fee, transport, finance, library, event, guardian

### Encrypted Credentials
- Database credentials are AES-128 encrypted in `MySQL.java`
- Use SetupConnection.java to configure database connection

## Build Instructions

### Using NetBeans
1. Open the project in NetBeans
2. Right-click project → Clean and Build
3. Run using: Right-click project → Run

### Using Command Line
```bash
cd C:\Users\ASUS\Documents\EduCore
ant clean
ant jar
```

### Main Class
- Main class: `lk.educore.schoolms.gui.SignIn`
- Application title: "EduCore School Management System"

## Authentication & Roles

### User Roles
1. **Admin** - Full access to all modules
2. **Teacher** - Access to attendance, exam management, student viewing
3. **Student** - Access to personal dashboard, results, fees, attendance

### Default Admin Credentials
- Username: `admin`
- Password: `admin123` (change after first login)
- These are inserted in the database SQL file

## Module Overview

### 1. Login & Setup
- **SignIn.java** - Main login screen with role-based routing
- **SetupConnection.java** - Database connection configuration wizard

### 2. Dashboard
- **Dashboard.java** - Main admin/teacher dashboard with sidebar navigation
- **DashboardPanel.java** - Welcome panel with statistics overview

### 3. Student Management (7 screens)
- **StudentManagement.java** - Main student list with CRUD operations
- **StudentRegistration.java** - New student registration with auto ID generation
- **StudentInformation.java** - Student details management
- **StudentInformationDialog.java** - Dialog for viewing/editing student info
- **StudentAddressView.java** - Address management panel
- **StudentMailDialog.java** - Email composition dialog for students
- **StudentView.java** - Comprehensive student details view

### 4. Teacher Management (5 screens)
- **TeacherManagement.java** - Main teacher list with CRUD operations
- **TeacherInformation.java** - Teacher details management
- **TeacherMailDialog.java** - Email composition dialog for teachers
- **AttendanceFrame.java** - QR code scanner for teacher attendance (OpenCV placeholder)
- **BasicSalaryOptions.java** - Salary configuration dialog

### 5. Fee Management (3 screens)
- **FeeManagement.java** - Main fee management interface
- **ViewFeeRecords.java** - Historical fee records with search/filter
- **FeeReceiptDialog.java** - Fee receipt display and print

### 6. Exam & Results (3 screens)
- **ExamManagement.java** - Exam scheduling and management
- **ResultSheet.java** - Result sheet generation
- **ResultDialog.java** - Individual result viewing

### 7. Academic Performance (1 screen)
- **AcademicPerformance.java** - Performance analytics and charts

### 8. Finance Management (1 screen)
- **FinanceManagement.java** - Financial transactions and reporting

### 9. Events & Notices (1 screen)
- **EventManagement.java** - School events and notice board

### 10. Parents/Guardians (3 screens)
- **GuardianManagement.java** - Guardian list and management
- **GuardianAddressView.java** - Guardian address management
- **GuardianDialog.java** - Guardian details dialog

### 11. Library & Inventory (1 screen)
- **LibraryManagement.java** - Book inventory and issue tracking

### 12. Utility Screens (4 screens)
- **BackupUtility.java** - Database backup and restore
- **AboutDialog.java** - Application information
- **HelpDialog.java** - Help documentation
- **SettingsDialog.java** - Application settings

### 13. Student Dashboard (1 screen)
- **StudentDashboard.java** - Student-specific view with profile, attendance, fees, results

## Key Features

### Security
- AES-128 encrypted database credentials
- Role-based access control
- Session management

### Email Integration
- Gmail SMTP integration
- Email with attachments
- QR code generation and email attachment
- Student registration email notification

#### Email Configuration
The SMTP password is **not** stored in the repository. It is read from a local, git-ignored `.env` file in the project root:

1. Copy the template: `Copy-Item .env.example .env` (Windows) or `cp .env.example .env` (macOS/Linux).
2. Put your Gmail App Password in `.env`:
   ```
   EDUCORE_EMAIL_PASSWORD=your-16-char-app-password
   ```
3. Start the application as usual — no OS environment variable is needed.

Notes:
- `.env` is listed in `.gitignore`; never commit it.
- The `.env` file is the **only** source for the email password — OS environment variables and system properties are ignored.
- The file is read from the application's working directory (the project root when run from NetBeans or `ant run`).
- Values may be wrapped in single or double quotes, and `export KEY=value` syntax is accepted.
- The file is re-read on every send, so changes apply without restarting.
- If no password is found, email sending fails with a clear "Email password is not configured" message.

### QR/Barcode Generation
- Student ID QR codes
- Library book barcodes
- Attendance QR scanning (OpenCV placeholder)

### Validation
- Email validation
- NIC validation (Sri Lankan format)
- Phone number validation
- Student ID format validation
- Required field validation

### Custom UI Components
- FlatLaf modern theme
- Gradient panels
- Rounded corners
- Custom dialogs
- Tabbed interfaces
- Search and filter functionality

## Reports (JasperReports)

### Report Templates
Located in `reports/` directory as .jrxml files:
1. StudentReport.jrxml
2. TeacherReport.jrxml
3. FeeReceipt.jrxml
4. ResultSheet.jrxml
5. FeeCollectionReport.jrxml
6. AttendanceReport.jrxml
7. SalaryReport.jrxml
8. GuardianReport.jrxml
9. ExamScheduleReport.jrxml
10. TransportReport.jrxml
11. LibraryReport.jrxml
12. EventReport.jrxml
13. FinanceReport.jrxml
14. StudentPerformanceReport.jrxml
15. GradeWiseReport.jrxml
16. BookIssueReport.jrxml
17. PendingFeesReport.jrxml

### Compiling Reports
Use JasperReports Studio to compile .jrxml to .jasper files, or compile programmatically.

## Resources

### Icons and Logos
Located in `src/lk/educore/schoolms/resources/icons/`
- logo.png (256x256)
- profile.png (64x64)
- Module icons (32x32 each)
- Notification icons (32x32 each)

## Dependencies

### Required Libraries
- MySQL Connector/J (8.0+)
- JavaMail API (for email)
- FlatLaf (UI theme)
- JasperReports (for reports)
- ZXing (for QR/barcode)
- OpenCV (for QR scanning - optional)

### Adding Dependencies in NetBeans
1. Right-click project → Properties
2. Libraries → Add JAR/Folder
3. Add required JAR files

## Configuration Files

### application.properties
```properties
app.name=EduCore School Management System
app.version=1.0.0
app.vendor=EduCore Software
```

### build.xml
Contains build configuration with manifest attributes for JAR creation.

## Development Guidelines

### Code Style
- Follow Java naming conventions
- Use meaningful variable names
- Add Javadoc comments for public methods
- Keep methods focused and concise

### GUI Guidelines
- Use consistent component sizes
- Apply FlatLaf theme
- Use proper layout managers
- Add proper spacing and padding
- Implement proper error handling

### Database Guidelines
- Use PreparedStatement for all queries
- Close connections, statements, and result sets
- Use transactions for multi-step operations
- Handle SQL exceptions properly

## Troubleshooting

### Database Connection Issues
1. Check MySQL service is running
2. Verify credentials in encrypted format
3. Use SetupConnection.java to reconfigure
4. Check MySQL port (default: 3306)

### Email Issues
1. Enable 2FA on Gmail
2. Generate App Password
3. Set the `EDUCORE_EMAIL_PASSWORD` environment variable (see Email Configuration)
4. Check internet connection

### Build Issues
1. Clean and rebuild project
2. Check for missing dependencies
3. Verify Java version (Java 8+ required)
4. Check NetBeans project settings

## Team Information

### Development Team
- Amiru Upek (Lead Developer)
- Amaya Y.G.N. 
- Sandeni Nisadara 

### Contact
- Email: amirupekw@gmail.com
- Support: amirupekw@gmail.com

## License
Proprietary - Copyright (C) 2026 EduCore Software. All rights reserved.

## Version History
- v1.0.0 - Initial release (2026)
  - Complete module implementation
  - Role-based authentication
  - Email integration
  - QR/barcode generation
  - JasperReports templates
  - Student dashboard