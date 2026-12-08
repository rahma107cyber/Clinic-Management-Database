-- Clinic Management System - SQL Server
-- Demo database with fictional sample data only.
IF DB_ID(N'ClinicManagementDB') IS NULL
    CREATE DATABASE ClinicManagementDB;
GO

USE ClinicManagementDB;
GO

IF OBJECT_ID(N'dbo.Appointments', N'U') IS NOT NULL DROP TABLE dbo.Appointments;
IF OBJECT_ID(N'dbo.MedicalRecords', N'U') IS NOT NULL DROP TABLE dbo.MedicalRecords;
IF OBJECT_ID(N'dbo.Doctors', N'U') IS NOT NULL DROP TABLE dbo.Doctors;
IF OBJECT_ID(N'dbo.Patients', N'U') IS NOT NULL DROP TABLE dbo.Patients;
GO

CREATE TABLE dbo.Patients (
    PatientID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    DateOfBirth DATE NULL,
    Gender NVARCHAR(10) NULL CHECK (Gender IN (N'Male', N'Female')),
    Phone NVARCHAR(20) NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.Doctors (
    DoctorID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Specialty NVARCHAR(80) NOT NULL,
    Phone NVARCHAR(20) NULL
);

CREATE TABLE dbo.Appointments (
    AppointmentID INT IDENTITY(1,1) PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    AppointmentDate DATETIME2 NOT NULL,
    Status NVARCHAR(20) NOT NULL DEFAULT N'Scheduled'
        CHECK (Status IN (N'Scheduled', N'Completed', N'Cancelled')),
    Notes NVARCHAR(300) NULL,
    CONSTRAINT FK_Appointments_Patients FOREIGN KEY (PatientID)
        REFERENCES dbo.Patients(PatientID),
    CONSTRAINT FK_Appointments_Doctors FOREIGN KEY (DoctorID)
        REFERENCES dbo.Doctors(DoctorID)
);

CREATE TABLE dbo.MedicalRecords (
    RecordID INT IDENTITY(1,1) PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATE NOT NULL,
    Diagnosis NVARCHAR(200) NOT NULL,
    Treatment NVARCHAR(300) NULL,
    CONSTRAINT FK_MedicalRecords_Patients FOREIGN KEY (PatientID)
        REFERENCES dbo.Patients(PatientID),
    CONSTRAINT FK_MedicalRecords_Doctors FOREIGN KEY (DoctorID)
        REFERENCES dbo.Doctors(DoctorID)
);
GO

INSERT INTO dbo.Patients (FullName, DateOfBirth, Gender, Phone) VALUES
(N'Ahmed Hassan', '1998-04-12', N'Male', '01000000001'),
(N'Mona Ali', '2001-09-23', N'Female', '01000000002'),
(N'Omar Samir', '1995-01-08', N'Male', '01000000003'),
(N'Farah Mostafa', '2003-06-17', N'Female', '01000000004'),
(N'Youssef Adel', '1989-11-30', N'Male', '01000000005');

INSERT INTO dbo.Doctors (FullName, Specialty, Phone) VALUES
(N'Dr. Salma Ibrahim', N'Pediatrics', '01100000001'),
(N'Dr. Karim Nabil', N'Dermatology', '01100000002'),
(N'Dr. Hany Fawzy', N'Internal Medicine', '01100000003');

INSERT INTO dbo.Appointments (PatientID, DoctorID, AppointmentDate, Status, Notes) VALUES
(1, 3, '2026-12-10T10:00:00', N'Scheduled', N'General check-up'),
(2, 2, '2026-12-10T11:30:00', N'Scheduled', N'Skin consultation'),
(3, 3, '2026-12-08T09:00:00', N'Completed', N'Follow-up visit'),
(4, 1, '2026-12-11T12:00:00', N'Scheduled', N'Routine consultation'),
(5, 3, '2026-12-07T14:00:00', N'Cancelled', N'Rescheduled by patient');

INSERT INTO dbo.MedicalRecords (PatientID, DoctorID, VisitDate, Diagnosis, Treatment) VALUES
(3, 3, '2026-12-08', N'Routine examination', N'Follow-up recommended'),
(5, 3, '2026-12-07', N'General consultation', N'Advice and monitoring');

-- Example queries
-- 1. List appointments with patient and doctor names
SELECT a.AppointmentID, p.FullName AS PatientName, d.FullName AS DoctorName,
       a.AppointmentDate, a.Status
FROM dbo.Appointments AS a
JOIN dbo.Patients AS p ON a.PatientID = p.PatientID
JOIN dbo.Doctors AS d ON a.DoctorID = d.DoctorID
ORDER BY a.AppointmentDate;

-- 2. Count appointments by status
SELECT Status, COUNT(*) AS AppointmentCount
FROM dbo.Appointments
GROUP BY Status;

-- 3. List medical records
SELECT p.FullName AS PatientName, d.FullName AS DoctorName,
       mr.VisitDate, mr.Diagnosis, mr.Treatment
FROM dbo.MedicalRecords AS mr
JOIN dbo.Patients AS p ON mr.PatientID = p.PatientID
JOIN dbo.Doctors AS d ON mr.DoctorID = d.DoctorID
ORDER BY mr.VisitDate DESC;
