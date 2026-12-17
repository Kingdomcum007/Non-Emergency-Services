# Hospital services with flutter project

Create a hospital services with flutter follow MVC pattern with database from .env file

## Design and frame

Detail of the design can be found in `hospital_services_frames.md`

## Database

Use data from .env file which already contain database with table and sample data

```
CREATE TABLE [Doctor] (
  [Doctor_ID] int PRIMARY KEY,
  [Doctor_Fullname] nvarchar(100),
  [Doctor_Birthday] date,
  [Doctor_Phone] nvarchar(15),
  [Start_date] datetime,
  [Terminated_date] datetime,
  [On_Duty] bit,
  [HID_ID] int,
  [Login_ID] int UNIQUE
)
GO

CREATE TABLE [Patient] (
  [Patient_ID] int PRIMARY KEY,
  [Patient_Fullname] nvarchar(100),
  [Patient_Birthday] date,
  [Patient_Phone] nvarchar(15),
  [Patient_Height] int,
  [Patient_Weight] int,
  [Patient_Sugar_Level] int,
  [Patient_Type_Code] int,
  [Login_ID] int UNIQUE
)
GO

CREATE TABLE [PatientType] (
  [Patient_Type_Code] int PRIMARY KEY,
  [Patient_Type] nvarchar(50)
)
GO

CREATE TABLE [Nurse] (
  [Nurse_ID] int PRIMARY KEY,
  [Nurse_Fullname] nvarchar(100),
  [Nurse_birthday] date,
  [Nurse_Phone] nvarchar(15),
  [Start_date] datetime,
  [Terminated_date] datetime,
  [On_Duty] bit,
  [HID_ID] int,
  [Login_ID] int UNIQUE
)
GO

CREATE TABLE [MedicalRecord] (
  [Medical_ID] int PRIMARY KEY,
  [Chat_ID] int,
  [Doctor_ID] int,
  [Medical_Detail] nvarchar(255),
  [Appointment_Date] datetime
)
GO

CREATE TABLE [Chat] (
  [Chat_ID] int PRIMARY KEY,
  [Chat_Name] nvarchar(50),
  [Patient_ID] int,
  [Nurse_ID] int,
  [Status] char(1)
)
GO

CREATE TABLE [Chat_Message] (
  [Message_ID] int PRIMARY KEY,
  [Chat_ID] int,
  [Message_Content] nvarchar(max),
  [Sender_ID] int,
  [Message_Timestamp] datetime
)
GO

CREATE TABLE [Chat_status] (
  [Status] char(1) PRIMARY KEY,
  [Status_detail] nvarchar(100)
)
GO

CREATE TABLE [Chat_Message_Edit_History] (
  [Edit_ID] int PRIMARY KEY,
  [Message_ID] int,
  [Message_Content_Old] nvarchar(max),
  [Message_Content_New] nvarchar(max),
  [Message_Edit_Timestamp] datetime
)
GO

CREATE TABLE [Login_Info] (
  [Login_ID] int PRIMARY KEY,
  [Login_Username] nvarchar(30) UNIQUE,
  [Login_Password] nvarchar(255),
  [User_Type] nvarchar(20)
)
GO

CREATE TABLE [Hospital] (
  [Hospital_ID] int PRIMARY KEY,
  [Hospital_Name] nvarchar(255)
)
GO

CREATE TABLE [Hospital_Department] (
  [Department_ID] int PRIMARY KEY,
  [Department_Name] nvarchar(255)
)
GO

CREATE TABLE [Department_In_Hospital] (
  [HID_ID] int PRIMARY KEY,
  [Hospital_ID] int,
  [Department_ID] int
)
GO

CREATE UNIQUE INDEX [Department_In_Hospital_index_0] ON [Department_In_Hospital] ("Hospital_ID", "Department_ID")
GO

ALTER TABLE [Chat] ADD FOREIGN KEY ([Nurse_ID]) REFERENCES [Nurse] ([Nurse_ID])
GO

ALTER TABLE [Chat] ADD FOREIGN KEY ([Patient_ID]) REFERENCES [Patient] ([Patient_ID])
GO

ALTER TABLE [Chat_Message] ADD FOREIGN KEY ([Chat_ID]) REFERENCES [Chat] ([Chat_ID])
GO

ALTER TABLE [Patient] ADD FOREIGN KEY ([Patient_Type_Code]) REFERENCES [PatientType] ([Patient_Type_Code])
GO

ALTER TABLE [MedicalRecord] ADD FOREIGN KEY ([Chat_ID]) REFERENCES [Chat] ([Chat_ID])
GO

ALTER TABLE [MedicalRecord] ADD FOREIGN KEY ([Doctor_ID]) REFERENCES [Doctor] ([Doctor_ID])
GO

ALTER TABLE [Chat_Message_Edit_History] ADD FOREIGN KEY ([Message_ID]) REFERENCES [Chat_Message] ([Message_ID])
GO

ALTER TABLE [Chat] ADD FOREIGN KEY ([Status]) REFERENCES [Chat_status] ([Status])
GO

ALTER TABLE [Department_In_Hospital] ADD FOREIGN KEY ([Hospital_ID]) REFERENCES [Hospital] ([Hospital_ID])
GO

ALTER TABLE [Department_In_Hospital] ADD FOREIGN KEY ([Department_ID]) REFERENCES [Hospital_Department] ([Department_ID])
GO

ALTER TABLE [Doctor] ADD FOREIGN KEY ([HID_ID]) REFERENCES [Department_In_Hospital] ([HID_ID])
GO

ALTER TABLE [Nurse] ADD FOREIGN KEY ([HID_ID]) REFERENCES [Department_In_Hospital] ([HID_ID])
GO

ALTER TABLE [Chat_Message] ADD FOREIGN KEY ([Sender_ID]) REFERENCES [Login_Info] ([Login_ID])
GO

ALTER TABLE [Doctor] ADD FOREIGN KEY ([Login_ID]) REFERENCES [Login_Info] ([Login_ID])
GO

ALTER TABLE [Nurse] ADD FOREIGN KEY ([Login_ID]) REFERENCES [Login_Info] ([Login_ID])
GO

ALTER TABLE [Patient] ADD FOREIGN KEY ([Login_ID]) REFERENCES [Login_Info] ([Login_ID])
GO

-- Disable constraint checks for tables with data
ALTER TABLE [Login_Info] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [Hospital] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [Hospital_Department] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [Department_In_Hospital] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [PatientType] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [Doctor] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [Nurse] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [Patient] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [Chat_status] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [Chat] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [MedicalRecord] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [Chat_Message] NOCHECK CONSTRAINT ALL;
GO
ALTER TABLE [Chat_Message_Edit_History] NOCHECK CONSTRAINT ALL;
GO
```

## Extra note

treat this project like real production app. If more context is needed ask user for information instead of making assumption.