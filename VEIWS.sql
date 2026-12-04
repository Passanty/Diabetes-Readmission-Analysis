-- 1. جدول الأبعاد (بيانات المرضى الثابتة)
CREATE VIEW vw_Dim_Patient AS
SELECT DISTINCT 
    patient_nbr, race, gender, age, weight
FROM dbo.diabetic_readmission;

-- 2. جدول الحقائق (الزيارات والمقاييس)
CREATE VIEW vw_Fact_Encounters AS
SELECT 
    encounter_id, patient_nbr, time_in_hospital, num_medications, 
    number_inpatient, number_emergency, A1Cresult, readmitted
FROM dbo.diabetic_readmission;