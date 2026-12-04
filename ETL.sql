-- إنشاء مساحة مخصصة للـ Data Warehouse
CREATE SCHEMA DW;
GO

-- 1. جدول أبعاد المرضى (Dim_Patient)
CREATE TABLE DW.Dim_Patient (
    PatientKey INT IDENTITY(1,1) PRIMARY KEY, -- مفتاح بديل (Surrogate Key)
    patient_nbr INT,
    race NVARCHAR(50),
    gender NVARCHAR(50),
    age_group NVARCHAR(50),
    age_numeric INT
);
GO

-- 2. جدول أبعاد التشخيص (Dim_Diagnosis)
-- هننقل فيه البيانات اللي عملناها في الـ View عشان تبقى جدول حقيقي
CREATE TABLE DW.Dim_Diagnosis (
    DiagnosisKey INT IDENTITY(1,1) PRIMARY KEY,
    diag_code NVARCHAR(50),
    Diagnosis_Description NVARCHAR(100)
);
GO

-- تعبئة جدول المرضى (مع إزالة التكرار عشان كل مريض يبقى له صف واحد)
INSERT INTO DW.Dim_Patient (patient_nbr, race, gender, age_group, age_numeric)
SELECT DISTINCT 
    patient_nbr, 
    race, 
    gender, 
    age,
    CASE 
        WHEN age = '[0-10)' THEN 5
        WHEN age = '[10-20)' THEN 15
        WHEN age = '[20-30)' THEN 25
        WHEN age = '[30-40)' THEN 35
        WHEN age = '[40-50)' THEN 45
        WHEN age = '[50-60)' THEN 55
        WHEN age = '[60-70)' THEN 65
        WHEN age = '[70-80)' THEN 75
        WHEN age = '[80-90)' THEN 85
        WHEN age = '[90-100)' THEN 95
    END AS age_numeric
FROM dbo.diabetic_data_clean;
GO

-- تعبئة جدول التشخيصات (من الـ View اللي عملناها قبل كده)
INSERT INTO DW.Dim_Diagnosis (diag_code, Diagnosis_Description)
SELECT diag_code, Diagnosis_Description FROM dbo.vw_Dim_Diagnosis;
GO
CREATE TABLE DW.Fact_Encounters (
    EncounterKey INT IDENTITY(1,1) PRIMARY KEY,
    encounter_id INT,
    patient_nbr INT,
    
    -- مفاتيح الربط (Foreign Keys)
    PatientKey INT, 
    
    -- المقاييس (Metrics/Measures)
    time_in_hospital INT,
    num_medications INT,
    num_lab_procedures INT,
    num_procedures INT,
    total_prior_visits INT,
    is_readmitted_30d INT -- 1 = Yes, 0 = No
);
GO

-- تعبئة جدول الحقائق عن طريق الربط (Join) مع جداول الأبعاد
INSERT INTO DW.Fact_Encounters (
    encounter_id, patient_nbr, PatientKey, 
    time_in_hospital, num_medications, num_lab_procedures, num_procedures, 
    total_prior_visits, is_readmitted_30d
)
SELECT 
    c.encounter_id, 
    c.patient_nbr, 
    p.PatientKey,
    c.time_in_hospital, 
    c.num_medications, 
    c.num_lab_procedures, 
    c.num_procedures,
    (c.number_outpatient + c.number_emergency + c.number_inpatient) AS total_prior_visits,
    CASE WHEN c.readmitted = '<30' THEN 1 ELSE 0 END AS is_readmitted_30d
FROM dbo.diabetic_data_clean c
LEFT JOIN DW.Dim_Patient p ON c.patient_nbr = p.patient_nbr;
GO