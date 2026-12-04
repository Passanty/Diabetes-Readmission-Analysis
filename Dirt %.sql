-- حساب نسبة القيم المفقودة (?) في الأعمدة المهمة
SELECT 
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN weight = '?' THEN 1 ELSE 0 END) AS Missing_Weight,
    SUM(CASE WHEN payer_code = '?' THEN 1 ELSE 0 END) AS Missing_Payer_Code,
    SUM(CASE WHEN medical_specialty = '?' THEN 1 ELSE 0 END) AS Missing_Specialty,
    SUM(CASE WHEN race = '?' THEN 1 ELSE 0 END) AS Missing_Race,
    SUM(CASE WHEN A1Cresult = 'None' THEN 1 ELSE 0 END) AS Missing_A1C_Test
FROM dbo.diabetic_readmission;

--  NULL تحويل علامات الاستفهام إلى عشان نقدر نعمل حسابات عليها
UPDATE dbo.diabetic_readmission SET weight = NULL WHERE weight = '?';
UPDATE dbo.diabetic_readmission SET payer_code = NULL WHERE payer_code = '?';
UPDATE dbo.diabetic_readmission SET medical_specialty = NULL WHERE medical_specialty = '?';
UPDATE dbo.diabetic_readmission SET race = NULL WHERE race = '?';
UPDATE dbo.diabetic_readmission SET diag_1 = NULL WHERE diag_1 = '?';
UPDATE dbo.diabetic_readmission SET diag_2 = NULL WHERE diag_2 = '?';
UPDATE dbo.diabetic_readmission SET diag_3 = NULL WHERE diag_3 = '?';