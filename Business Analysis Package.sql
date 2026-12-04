-- Readmission Cascade 
--الفكرة البيزنسية: مش كل مريض رجع مرة زي اللي رجع 5 مرات. عايزين نعرف مين "المدمنين" على السرير،
--بيستهلكوا نسبة قد إيه من أيام الإقامة.
WITH Patient_Encounter_History AS (
    SELECT 
        patient_nbr,
        COUNT(*) AS Total_Encounters,
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS Total_Readmissions,
        SUM(time_in_hospital) AS Total_Hospital_Days,
        CAST(AVG(CAST(time_in_hospital AS FLOAT)) AS DECIMAL(10,2)) AS Avg_LOS,
        SUM(num_medications) AS Total_Meds,
        COUNT(DISTINCT diag_1) AS Distinct_Primary_Diagnoses
    FROM dbo.diabetic_data_clean
    GROUP BY patient_nbr
),
Cascade_Segmentation AS (
    SELECT 
        *,
        CASE 
            WHEN Total_Readmissions >= 3 THEN '1. Super Utilizer (3+)'
            WHEN Total_Readmissions = 2 THEN '2. Frequent Flyer (2)'
            WHEN Total_Readmissions = 1 THEN '3. Single Readmission (1)'
            ELSE '4. No Readmission (0)'
        END AS Utilization_Category
    FROM Patient_Encounter_History
)
SELECT 
    Utilization_Category,
    COUNT(patient_nbr) AS Patient_Count,
    SUM(Total_Encounters) AS Total_Encounters,
    SUM(Total_Hospital_Days) AS Total_Hospital_Days,
    CAST(SUM(Total_Hospital_Days) * 100.0 / 
        (SELECT SUM(Total_Hospital_Days) FROM Patient_Encounter_History) AS DECIMAL(10,2)) AS Pct_of_Bed_Days,
    CAST(AVG(Avg_LOS) AS DECIMAL(10,2)) AS Avg_LOS_Per_Visit,
    CAST(SUM(Total_Meds) * 1.0 / SUM(Total_Encounters) AS DECIMAL(10,2)) AS Avg_Meds_Per_Visit
FROM Cascade_Segmentation
GROUP BY Utilization_Category
ORDER BY Utilization_Category;

--Query 2: Statistical Outlier Detection — كشف الشواذ الإحصائية
WITH Patient_Stats AS (
    SELECT 
        patient_nbr,
        COUNT(*) AS Encounters,
        SUM(time_in_hospital) AS Total_LOS,
        SUM(CASE WHEN readmitted = '<30' THEN 1 ELSE 0 END) AS Readmission_Count
    FROM dbo.diabetic_data_clean
    GROUP BY patient_nbr
),
Stats_Benchmarks AS (
    SELECT 
        AVG(CAST(Total_LOS AS FLOAT)) AS Mean_LOS,
        STDEV(CAST(Total_LOS AS FLOAT)) AS StdDev_LOS,
        PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY Total_LOS) 
            OVER() AS P95_LOS,
        PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY Total_LOS) 
            OVER() AS P99_LOS
    FROM Patient_Stats
)
SELECT 
    CASE 
        WHEN ps.Total_LOS > b.P99_LOS THEN '1. Extreme Outlier (Top 1%)'
        WHEN ps.Total_LOS > b.P95_LOS THEN '2. High Outlier (Top 5%)'
        WHEN ps.Total_LOS > b.Mean_LOS + (2 * b.StdDev_LOS) THEN '3. Statistical Outlier (>2σ)'
        ELSE '4. Normal Range'
    END AS Outlier_Classification,
    COUNT(*) AS Patient_Count,
    CAST(AVG(CAST(Encounters AS FLOAT)) AS DECIMAL(10,2)) AS Avg_Encounters,
    CAST(AVG(CAST(Total_LOS AS FLOAT)) AS DECIMAL(10,2)) AS Avg_Total_LOS,
    CAST(AVG(CAST(Readmission_Count AS FLOAT)) AS DECIMAL(10,2)) AS Avg_Readmissions,
    CAST(SUM(Total_LOS) * 100.0 / 
        (SELECT SUM(Total_LOS) FROM Patient_Stats) AS DECIMAL(10,2)) AS Pct_of_All_Bed_Days
FROM Patient_Stats ps
CROSS JOIN Stats_Benchmarks b
GROUP BY 
    CASE 
        WHEN ps.Total_LOS > b.P99_LOS THEN '1. Extreme Outlier (Top 1%)'
        WHEN ps.Total_LOS > b.P95_LOS THEN '2. High Outlier (Top 5%)'
        WHEN ps.Total_LOS > b.Mean_LOS + (2 * b.StdDev_LOS) THEN '3. Statistical Outlier (>2σ)'
        ELSE '4. Normal Range'
    END
ORDER BY Outlier_Classification;